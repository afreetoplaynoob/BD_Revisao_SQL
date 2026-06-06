USE master
GO
CREATE DATABASE revisao_ex01
GO
USE revisao_ex01
GO

CREATE TABLE aluno (
    ra INT NOT NULL,
    nome VARCHAR(20) NOT NULL,
    sobrenome VARCHAR(60) NOT NULL,
    rua VARCHAR(100) NOT NULL,
    numero INT NOT NULL,
    bairro VARCHAR(80) NOT NULL,
    cep INT NOT NULL,
    telefone INT
)
GO

CREATE TABLE curso (
    codigo INT NOT NULL,
    nome VARCHAR(80) NOT NULL,
    carga_horaria INT NOT NULL,
    turno VARCHAR(10) NOT NULL
)
GO

CREATE TABLE disciplina (
    codigo INT NOT NULL,
    nome VARCHAR(80) NOT NULL,
    carga_horaria INT NOT NULL,
    turno VARCHAR(10) NOT NULL,
    semestre INT NOT NULL
)
GO

INSERT INTO aluno VALUES
(12345, 'José', 'Silva', 'Almirante Noronha', 236, 'Jardim São Paulo', 1589000, 69875287),
(12346, 'Ana', 'Maria Bastos', 'Anhaia', 1568, 'Barra Funda', 3569000, 25698526),
(12347, 'Mario', 'Santos', 'XV de Novembro', 1841, 'Centro', 1020030, NULL),
(12348, 'Marcia', 'Neves', 'Voluntários da Patria', 225, 'Santana', 2785090, 78964152)
GO

INSERT INTO curso VALUES
(1, 'Informática', 2800, 'Tarde'),
(2, 'Informática', 2800, 'Noite'),
(3, 'Logística', 2650, 'Tarde'),
(4, 'Logística', 2650, 'Noite'),
(5, 'Plásticos', 2500, 'Tarde'),
(6, 'Plásticos', 2500, 'Noite')
GO

INSERT INTO disciplina VALUES
(1, 'Informática', 4, 'Tarde', 1),
(2, 'Informática', 4, 'Noite', 1),
(3, 'Quimica', 4, 'Tarde', 1),
(4, 'Quimica', 4, 'Noite', 1),
(5, 'Banco de Dados I', 2, 'Tarde', 3),
(6, 'Banco de Dados I', 2, 'Noite', 3),
(7, 'Estrutura de Dados', 4, 'Tarde', 4),
(8, 'Estrutura de Dados', 4, 'Noite', 4)
GO

/* 
Consultar:

Nome e sobrenome, como nome completo dos Alunos Matriculados
*/
SELECT nome + ' ' + sobrenome AS nome_completo
FROM aluno

/* 
Rua, nº , Bairro e CEP como Endereço do aluno que não tem telefone
*/
SELECT CONCAT(rua, ' ', numero, ' ', bairro, ' ', cep) AS endereco
FROM aluno
WHERE telefone IS null

/* 
Telefone do aluno com RA 12348
*/
SELECT telefone
FROM aluno
WHERE ra = 12348

/* 
Nome e Turno dos cursos com 2800 horas
*/
SELECT
    nome,
    turno
FROM curso
WHERE carga_horaria = 2800

/*
O semestre do curso de Banco de Dados I noite
*/
SELECT semestre
FROM disciplina
WHERE nome = 'Banco de Dados I'
    AND turno = 'Noite'