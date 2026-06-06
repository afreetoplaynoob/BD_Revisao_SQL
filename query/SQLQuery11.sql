USE master
GO
CREATE DATABASE revisao_ex11
GO
USE revisao_ex11
GO

CREATE TABLE plano_saude (
    codigo INT,
    nome VARCHAR(80) NOT NULL,
    telefone VARCHAR(8) NOT NULL

    CONSTRAINT pk_plano PRIMARY KEY (codigo)
)
GO

CREATE TABLE paciente (
    cpf VARCHAR(11),
    nome VARCHAR(80) NOT NULL,
    rua VARCHAR(100) NOT NULL,
    numero INT NOT NULL,
    bairro VARCHAR(50) NOT NULL,
    telefone VARCHAR(8) NOT NULL,
    plano_saude INT

    CONSTRAINT pk_paciente PRIMARY KEY (cpf),
    CONSTRAINT fk_paciente_plano FOREIGN KEY (plano_saude) REFERENCES plano_saude(codigo)
)
GO

CREATE TABLE medico (
    codigo INT,
    nome VARCHAR(80) NOT NULL,
    especialidade VARCHAR(50) NOT NULL,
    plano_saude INT

    CONSTRAINT pk_medico PRIMARY KEY (codigo),
    CONSTRAINT fk_medico_plano FOREIGN KEY (plano_saude) REFERENCES plano_saude(codigo)
)
GO

CREATE TABLE consulta (
    medico INT,
    paciente VARCHAR(11),
    data_consulta DATE NOT NULL,
    hora_consulta TIME NOT NULL,
    data_hora_consulta DATETIME NOT NULL,
    diagnostico VARCHAR(100) NOT NULL

    PRIMARY KEY (medico, paciente, data_hora_consulta),
    CONSTRAINT fk_consulta_medico FOREIGN KEY (medico) REFERENCES medico(codigo),
    CONSTRAINT fk_consulta_paciente FOREIGN KEY (paciente) REFERENCES paciente(cpf)
)
GO

INSERT INTO plano_saude (codigo, nome, telefone) VALUES
(1234, 'Amil', '41599856'),
(2345, 'Sul América', '45698745'),
(3456, 'Unimed', '48759836'),
(4567, 'Bradesco Saúde', '47265897'),
(5678, 'Intermédica', '41415269')
GO

INSERT INTO paciente (cpf, nome, rua, numero, bairro, telefone, plano_saude) VALUES
('85987458920', 'Maria Paula', 'R. Voluntários da Pátria', '589', 'Santana', '98458741', 2345),
('87452136900', 'Ana Julia', 'R. XV de Novembro', '657', 'Centro', '69857412', 5678),
('23659874100', 'João Carlos', 'R. Sete de Setembro', '12', 'República', '74859632', 1234),
('63259874100', 'José Lima', 'R. Anhaia', '768', 'Barra Funda', '96524156', 2345)
GO

INSERT INTO medico (codigo, nome, especialidade, plano_saude) VALUES
(1, 'Claudio', 'Clínico Geral', 1234),
(2, 'Larissa', 'Ortopedista', 2345),
(3, 'Juliana', 'Otorrinolaringologista', 4567),
(4, 'Sérgio', 'Pediatra', 1234),
(5, 'Julio', 'Clínico Geral', 4567),
(6, 'Samara', 'Cirurgião', 1234)
GO

INSERT INTO consulta (medico, paciente, data_consulta, hora_consulta, data_hora_consulta, diagnostico) VALUES
(1, '85987458920', '2021-02-10', '10:30:00', '2021-02-10 10:30:00', 'Gripe'),
(2, '23659874100', '2021-02-10', '11:00:00', '2021-02-10 11:00:00', 'Pé Fraturado'),
(4, '85987458920', '2021-02-11', '14:00:00', '2021-02-11 14:00:00', 'Pneumonia'),
(1, '23659874100', '2021-02-11', '15:00:00', '2021-02-11 15:00:00', 'Asma'),
(3, '87452136900', '2021-02-11', '16:00:00', '2021-02-11 16:00:00', 'Sinusite'),
(5, '63259874100', '2021-02-11', '17:00:00', '2021-02-11 17:00:00', 'Rinite'),
(4, '23659874100', '2021-02-11', '18:00:00', '2021-02-11 18:00:00', 'Asma'),
(5, '63259874100', '2021-02-12', '10:00:00', '2021-02-12 10:00:00', 'Rinoplastia')
GO

/*
Consultar Nome e especialidade dos médicos da Amil
*/
SELECT m.nome, m.especialidade
FROM medico m
JOIN plano_saude p ON m.plano_saude = p.codigo
WHERE p.nome = 'Amil'

/*
Consultar Nome, Endereço concatenado, Telefone e Nome do Plano de Saúde de todos os pacientes
*/
SELECT 
    p.nome,
    CONCAT(p.rua, ', ', p.numero, ' - ', p.bairro) AS endereco_concatenado,
    p.telefone,
    ps.nome AS nome_plano
FROM paciente p
JOIN plano_saude ps ON p.plano_saude = ps.codigo

/*
Consultar Telefone do Plano de  Saúde de Ana Júlia
*/
SELECT ps.telefone
FROM paciente p
JOIN plano_saude ps ON p.plano_saude = ps.codigo
WHERE p.nome = 'Ana Julia'

/*
Consultar Plano de Saúde que não tem pacientes cadastrados
*/
SELECT nome
FROM plano_saude
WHERE codigo NOT IN (
    SELECT DISTINCT plano_saude 
    FROM paciente 
    WHERE plano_saude IS NOT NULL
)

/*
Consultar Planos de Saúde que não tem médicos cadastrados
*/
SELECT nome
FROM plano_saude
WHERE codigo NOT IN (
    SELECT DISTINCT plano_saude 
    FROM medico 
    WHERE plano_saude IS NOT NULL
)

/*
Consultar Data da consulta, Hora da consulta, nome do médico, nome do paciente e diagnóstico de todas as consultas
*/
SELECT 
    c.data_consulta,
    CONVERT(VARCHAR(5), c.hora_consulta, 108) AS hora_consulta,
    m.nome AS nome_medico,
    p.nome AS nome_paciente,
    c.diagnostico
FROM consulta c
JOIN medico m ON c.medico = m.codigo
JOIN paciente p ON c.paciente = p.cpf

/*
Consultar Nome do médico, data e hora de consulta e diagnóstico de José Lima
*/
SELECT 
    m.nome AS nome_medico,
    c.data_consulta,
    CONVERT(VARCHAR(5), c.hora_consulta, 108) AS hora_consulta,
    c.diagnostico
FROM consulta c
JOIN medico m ON c.medico = m.codigo
JOIN paciente p ON c.paciente = p.cpf
WHERE p.nome = 'José Lima'

/*
Consultar Diagnóstico e Quantidade de consultas que aquele diagnóstico foi dado (Coluna deve chamar qtd)
*/
SELECT 
    diagnostico,
    COUNT(*) AS qtd
FROM consulta
GROUP BY diagnostico

/*
Consultar Quantos Planos de Saúde que não tem médicos cadastrados
*/
SELECT COUNT(*) AS qtd
FROM plano_saude AS ps
LEFT OUTER JOIN medico AS m ON ps.codigo = m.plano_saude
WHERE m.plano_saude IS NULL

/*
Alterar o nome de João Carlos para João Carlos da Silva
*/
UPDATE paciente
SET nome = 'João Carlos da Silva'
WHERE nome = 'João Carlos'

/*
Deletar o plano de Saúde Unimed
*/
DELETE FROM plano_saude
WHERE nome = 'Unimed'

/*
Renomear a coluna Rua da tabela Paciente para Logradouro
*/
EXEC sp_rename 'paciente.rua', 'logradouro', 'COLUMN'
GO
SELECT * FROM paciente

/*
Inserir uma coluna, na tabela Paciente, de nome data_nasc e inserir os valores (1990-04-18,1981-03-25,2004-09-04 e 1986-06-18) respectivamente
*/
ALTER TABLE paciente
ADD data_nasc DATE

UPDATE paciente
SET data_nasc = '1990-04-18'
WHERE nome = 'Maria Paula'

UPDATE paciente
SET data_nasc = '1981-03-25'
WHERE nome = 'Ana Julia'

UPDATE paciente
SET data_nasc = '2004-09-04'
WHERE nome = 'João Carlos da Silva'

UPDATE paciente
SET data_nasc = '1986-06-18'
WHERE nome = 'José Lima'

SELECT * FROM paciente