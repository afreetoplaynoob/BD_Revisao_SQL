USE master
GO
CREATE DATABASE revisao_ex03
GO
USE revisao_ex03
GO

CREATE TABLE paciente (
    cpf VARCHAR(11),
    nome VARCHAR(80) NOT NULL,
    rua VARCHAR(80) NOT NULL,
    numero INT NOT NULL,
    bairro VARCHAR(80) NOT NULL,
    telefone INT,
    data_nasc DATE NOT NULL
    CONSTRAINT pk_paciente PRIMARY KEY (cpf)
)
GO

CREATE TABLE medico (
    codigo INT,
    nome VARCHAR(80) NOT NULL,
    especialidade VARCHAR(80) NOT NULL

    CONSTRAINT pk_medico PRIMARY KEY (codigo)
)
GO

CREATE TABLE prontuario (
    data_prontuario DATE,
    cpf_paciente VARCHAR(11),
    codigo_medico INT,
    diagnostico VARCHAR(80) NOT NULL,
    medicamento VARCHAR(80) NOT NULL

    CONSTRAINT pk_prontuario PRIMARY KEY (data_prontuario, cpf_paciente, codigo_medico),
    CONSTRAINT fk_prontuario_paciente FOREIGN KEY (cpf_paciente) REFERENCES paciente(cpf),
    CONSTRAINT fk_prontuario_medico FOREIGN KEY (codigo_medico) REFERENCES medico(codigo)
)
GO

INSERT INTO paciente (cpf, nome, rua, numero, bairro, telefone, data_nasc) VALUES
('35454562890', 'José Rubens', 'Campos Salles', 2750, 'Centro', 21450998, '1954-10-18'),
('29865439810', 'Ana Claudia', 'Sete de Setembro', 178, 'Centro', 97382764, '1960-05-29'),
('82176534800', 'Marcos Aurélio', 'Timóteo Penteado', 236, 'Vila Galvão', 68172651, '1980-09-24'),
('12386758770', 'Maria Rita', 'Castello Branco', 7765, 'Vila Rosália', NULL, '1975-03-30'),
('92173458910', 'Joana de Souza', 'XV de Novembro', 298, 'Centro', 21276578, '1944-04-24')
GO

INSERT INTO medico (codigo, nome, especialidade) VALUES
(1, 'Wilson Cesar', 'Pediatra'),
(2, 'Marcia Matos', 'Geriatra'),
(3, 'Carolina Oliveira', 'Ortopedista'),
(4, 'Vinicius Araujo', 'Clínico Geral')
GO

INSERT INTO prontuario (data_prontuario, cpf_paciente, codigo_medico, diagnostico, medicamento) VALUES
-- ano nao definido na tabela original
('2025-09-10', '35454562890', 2, 'Reumatismo', 'Celebra'),
('2025-09-10', '92173458910', 2, 'Renite Alérgica', 'Allegra'),
('2025-09-12', '29865439810', 1, 'Inflamação de garganta', 'Nimesulida'),
('2025-09-13', '35454562890', 2, 'H1N1', 'Tamiflu'),
('2025-09-15', '82176534800', 4, 'Gripe', 'Resprin'),
('2025-09-15', '12386758770', 3, 'Braço Quebrado', 'Dorflex + Gesso')
GO

/*
Consultar:

Nome e Endereço (concatenado) dos pacientes com mais de 50 anos
*/
SELECT
    nome,
    rua + ', ' + CAST(numero AS VARCHAR) + ' - ' + bairro AS endereco_completo
FROM paciente
WHERE DATEDIFF(y, data_nasc, GETDATE()) > 50

/*
Qual a especialidade de Carolina Oliveira
*/
SELECT especialidade
FROM medico
WHERE nome = 'Carolina Oliveira'

/*
Qual medicamento receitado para reumatismo
*/
SELECT medicamento
FROM prontuario
WHERE diagnostico = 'Reumatismo'

/*
Consultar em subqueries:

Diagnóstico e Medicamento do paciente José Rubens em suas consultas
*/
SELECT
    diagnostico,
    medicamento
FROM prontuario
WHERE cpf_paciente = (
    SELECT cpf
    FROM paciente
    WHERE nome = 'José Rubens'
)

/*
Nome e especialidade do(s) Médico(s) que atenderam José Rubens. Caso a especialidade tenha mais de 3 letras, mostrar apenas as 3 primeiras letras concatenada com um ponto final (.)
*/
SELECT
    md.nome,
    CASE
        WHEN LEN(md.especialidade) > 3
        THEN SUBSTRING(md.especialidade, 1, 3) + '.'
        ELSE md.especialidade
    END AS especialidade
FROM medico AS md
INNER JOIN prontuario AS pr ON md.codigo = pr.codigo_medico
WHERE pr.cpf_paciente = (
    SELECT cpf
    FROM paciente
    WHERE nome = 'José Rubens'
)

/*
CPF (Com a máscara XXX.XXX.XXX-XX), Nome, Endereço completo (Rua, nº - Bairro), Telefone (Caso nulo, mostrar um traço (-)) dos pacientes do médico Vinicius
*/
SELECT
    SUBSTRING(pa.cpf, 1, 3) + '.' + SUBSTRING(pa.cpf, 4, 3) + '.' + SUBSTRING(pa.cpf, 7, 3) + '-' + SUBSTRING(pa.cpf, 10, 2) AS cpf,
    pa.nome,
    pa.rua + ', ' + CAST(pa.numero AS VARCHAR) + ' - ' + pa.bairro AS endereco_completo,
    CASE
        WHEN pa.telefone IS NULL
        THEN '-'
        ELSE CAST(pa.telefone AS VARCHAR)
    END AS telefone
FROM paciente AS pa
INNER JOIN prontuario AS pr ON pa.cpf = pr.cpf_paciente
WHERE pr.codigo_medico = (
    SELECT codigo
    FROM medico
    WHERE nome LIKE 'Vinicius%'
)

/*
Quantos dias fazem da consulta de Maria Rita até hoje
*/
SELECT DATEDIFF(d, data_prontuario, GETDATE()) AS dias_fazem
FROM prontuario
WHERE cpf_paciente = (
    SELECT cpf
    FROM paciente
    WHERE nome = 'Maria Rita'
)

/*
Alterar o telefone da paciente Maria Rita, para 98345621
*/
UPDATE paciente
SET telefone = 98345621
WHERE nome = 'Maria Rita'

SELECT telefone
FROM paciente
WHERE nome = 'Maria Rita'

/*
Alterar o Endereço de Joana de Souza para Voluntários da Pátria, 1980, Jd. Aeroporto
*/
UPDATE paciente
SET
    rua = 'Voluntários da Pátria',
    numero = 1980,
    bairro = 'Jd. Aeroporto'
WHERE nome = 'Joana de Souza'

SELECT rua + ', ' + CAST(numero AS VARCHAR) + ' - ' + bairro AS endereco_completo
FROM paciente
WHERE nome = 'Joana de Souza'