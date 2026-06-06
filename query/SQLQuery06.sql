USE master
GO
CREATE DATABASE revisao_ex06
GO
USE revisao_ex06
GO

CREATE TABLE motorista (
    codigo INT,
    nome VARCHAR(80) NOT NULL,
    idade INT NOT NULL,
    naturalidade VARCHAR(50) NOT NULL

    CONSTRAINT pk_motorista PRIMARY KEY (codigo)
)
GO

CREATE TABLE onibus (
    placa VARCHAR(7),
    marca VARCHAR(20) NOT NULL,
    ano INT NOT NULL,
    descricao VARCHAR(80) NOT NULL

    CONSTRAINT pk_onibus PRIMARY KEY (placa)
)
GO

CREATE TABLE viagem (
    codigo INT,
    onibus VARCHAR(7),
    motorista INT,
    hora_saida TIME(0) NOT NULL,
    hora_chegada TIME(0) NOT NULL,
    destino VARCHAR(100)

    CONSTRAINT pk_viagem PRIMARY KEY (codigo)
    CONSTRAINT fk_viagem_onibus FOREIGN KEY (onibus) REFERENCES onibus(placa),
    CONSTRAINT fk_viagem_motorista FOREIGN KEY (motorista) REFERENCES motorista(codigo)
)
GO

INSERT INTO motorista (codigo, nome, idade, naturalidade) VALUES
(12341, 'Julio Cesar', 48, 'São Paulo'),
(12342, 'Mario Carmo', 27, 'Americana'),
(12343, 'Lucio Castro', 53, 'Campinas'),
(12344, 'André Figueiredo', 33, 'São Paulo'),
(12345, 'Luiz Carlos', 23, 'São Paulo')
GO

INSERT INTO onibus (placa, marca, ano, descricao) VALUES
('adf0965', 'Mercedes', 1999, 'Leito'),
('bhg7654', 'Mercedes', 2002, 'Sem Banheiro'),
('dtr2093', 'Mercedes', 2001, 'Ar Condicionado'),
('gui7625', 'Volvo', 2001, 'Ar Condicionado')
GO

INSERT INTO viagem (codigo, onibus, motorista, hora_saida, hora_chegada, destino) VALUES
(101, 'adf0965', 12343, '10:00', '12:00', 'Campinas'),
(102, 'gui7625', 12341, '7:00', '12:00', 'Araraquara'),
(103, 'bhg7654', 12345, '14:00', '22:00', 'Rio de Janeiro'),
(104, 'dtr2093', 12344, '18:00', '21:00', 'Sorocaba')
GO

-- Consultar, da tabela viagem, todas as horas de chegada e saída, convertidas em formato HH:mm (108) e seus destinos
SELECT
    CONVERT(VARCHAR(5), hora_saida, 108) AS hora_saida,
    CONVERT(VARCHAR(5), hora_chegada, 108) AS hora_chegada
FROM viagem

-- Consultar, com subquery, o nome do motorista que viaja para Sorocaba
SELECT nome
FROM motorista
WHERE codigo = (
    SELECT motorista
    FROM viagem
    WHERE destino = 'Sorocaba'
)

-- Consultar, com subquery, a descrição do ônibus que vai para o Rio de Janeiro
SELECT descricao
FROM onibus
WHERE placa = (
    SELECT onibus
    FROM viagem
    WHERE destino = 'Rio de Janeiro'
)

-- Consultar, com Subquery, a descrição, a marca e o ano do ônibus dirigido por Luiz Carlos
SELECT
    descricao,
    marca,
    ano
FROM onibus
WHERE placa = (
    SELECT onibus
    FROM viagem
    WHERE motorista = (
        SELECT codigo
        FROM motorista
        WHERE nome = 'Luiz Carlos'
    )
)

--Consultar o nome, a idade e a naturalidade dos motoristas com mais de 30 anos
SELECT
    nome,
    idade,
    naturalidade
FROM motorista
WHERE idade > 30