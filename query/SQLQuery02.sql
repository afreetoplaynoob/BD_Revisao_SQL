USE master
GO
CREATE DATABASE revisao_ex02
GO
USE revisao_ex02
GO

CREATE TABLE carro (
    placa VARCHAR(7) PRIMARY KEY,
    marca VARCHAR(20) NOT NULL,
    modelo VARCHAR(20) NOT NULL,
    cor VARCHAR(20) NOT NULL,
    ano INT NOT NULL
)

CREATE TABLE cliente (
    nome VARCHAR(80) PRIMARY KEY,
    logradouro VARCHAR(100) NOT NULL,
    numero INT NOT NULL,
    bairro VARCHAR(80) NOT NULL,
    telefone VARCHAR(9) NOT NULL,
    carro VARCHAR(7),
    FOREIGN KEY (carro) REFERENCES carro(placa)
)

CREATE TABLE peca (
    codigo INT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    valor INT NOT NULL -- entrada na tabela original eh apenas numeros inteiros
)

CREATE TABLE servico (
    carro VARCHAR(7),
    peca INT,
    quantidade INT NOT NULL,
    valor INT NOT NULL, -- entrada na tabela original eh apenas numeros inteiros
    data_servico DATE NOT NULL,
    PRIMARY KEY (carro, peca, data_servico),
    FOREIGN KEY (carro) REFERENCES carro(placa),
    FOREIGN KEY (peca) REFERENCES peca(codigo)
)

INSERT INTO carro VALUES
('AFT9087', 'VW', 'Gol', 'Preto', 2007),
('DXO9876', 'Ford', 'Ka', 'Azul', 2000),
('EGT4631', 'Renault', 'Clio', 'Verde', 2004),
('LKM7380', 'Fiat', 'Palio', 'Prata', 1997),
('BCD7521', 'Ford', 'Fiesta', 'Preto', 1999)

INSERT INTO cliente VALUES
('João Alves', 'R. Pereira Barreto', 1258, 'Jd. Oliveiras', '2154-9658', 'DXO9876'),
('Ana Maria', 'R. 7 de Setembro', 259, 'Centro', '9658-8541', 'LKM7380'),
('Clara Oliveira', 'Av. Nações Unidas', 10254, 'Pinheiros', '2458-9658', 'EGT4631'),
('José Simões', 'R. XV de Novembro', 36, 'Água Branca', '7895-2459', 'BCD7521'),
('Paula Rocha', 'R. Anhaia', 548, 'Barra Funda', '6958-2548', 'AFT9087')

INSERT INTO peca VALUES
(1, 'Vela', 70.00),
(2, 'Correia Dentada', 125.00),
(3, 'Trambulador', 90.00),
(4, 'Filtro de Ar', 30.00)

INSERT INTO servico VALUES
('DXO9876', 1, 4, 280.00, '2020-08-01'),
('DXO9876', 4, 1, 30.00, '2020-08-01'),
('EGT4631', 3, 1, 90.00, '2020-08-02'),
('DXO9876', 2, 1, 125.00, '2020-08-07')

/*
Consultar em Subqueries
Telefone do dono do carro Ka, Azul
*/
SELECT telefone
FROM cliente
WHERE carro = (
    SELECT placa
    FROM carro
    WHERE modelo = 'KA'
        AND cor = 'Azul'
    )

/*
Endereço concatenado do cliente que fez o serviço do dia 2020-08-02
*/
SELECT CONCAT(logradouro, ', ', numero, ' - ', bairro) AS endereco_completo
FROM cliente
WHERE carro = (
    SELECT carro 
    FROM servico 
    WHERE data_servico = '2020-08-02'
)

/*
Consultar:

Placas dos carros de anos anteriores a 2001
*/
SELECT placa
FROM carro
WHERE ano < 2001

/*
Marca, modelo e cor, concatenado dos carros posteriores a 2005
*/
SELECT CONCAT(marca, ' ', modelo, ' - Cor: ', Cor) AS descricao_carro 
FROM carro 
WHERE ano > 2005

/*
Código e nome das peças que custam menos de R$80,00
*/
SELECT
    codigo,
    nome
FROM peca
WHERE valor < 80