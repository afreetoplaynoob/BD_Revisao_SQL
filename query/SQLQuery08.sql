USE master
GO
CREATE DATABASE revisao_ex08
GO
USE revisao_ex08
GO

CREATE TABLE cliente (
    codigo INT,
    nome VARCHAR(80) NOT NULL,
    endereco VARCHAR(100) NOT NULL,
    telefone VARCHAR(8) NOT NULL,
    telefone_comercial VARCHAR(8)

    CONSTRAINT pk_cliente PRIMARY KEY (codigo)
)
GO

CREATE TABLE tipo_mercadoria (
    codigo INT,
    nome VARCHAR(50) NOT NULL

    CONSTRAINT pk_tipo_merc PRIMARY KEY (codigo)
)
GO

CREATE TABLE corredor (
    codigo INT,
    tipo INT NULL,
    nome VARCHAR(50)

    CONSTRAINT pk_corredor PRIMARY KEY (codigo)
    CONSTRAINT fk_corredor_tipo_merc FOREIGN KEY (tipo) REFERENCES tipo_mercadoria(codigo)
)
GO

CREATE TABLE mercadoria (
    codigo INT,
    nome VARCHAR(50) NOT NULL,
    corredor INT NOT NULL,
    tipo INT NOT NULL,
    valor DECIMAL(4,1) NOT NULL

    CONSTRAINT pk_merc PRIMARY KEY (codigo)
    CONSTRAINT fk_merc_corredor FOREIGN KEY (corredor) REFERENCES corredor(codigo),
    CONSTRAINT fk_merc_tipo_merc FOREIGN KEY (tipo) REFERENCES tipo_mercadoria(codigo)
)
GO

CREATE TABLE compra (
    nota_fiscal INT,
    codigo_cliente INT NOT NULL,
    valor INT NOT NULL

    CONSTRAINT pk_compra PRIMARY KEY (nota_fiscal)
    CONSTRAINT fk_compra_cliente FOREIGN KEY (codigo_cliente) REFERENCES cliente(codigo),
)
GO

INSERT INTO cliente (codigo, nome, endereco, telefone, telefone_comercial) VALUES
(1, 'Luis Paulo', 'R. Xv de Novembro, 100', 45657878, NULL),
(2, 'Maria Fernanda', 'R. Anhaia, 1098', 27289098, 40040090),
(3, 'Ana Claudia', 'Av. Voluntários da Pátria, 876', 21346548, NULL),
(4, 'Marcos Henrique', 'R. Pantojo, 76', 51425890, 30394540),
(5, 'Emerson Souza', 'R. Pedro Álvares Cabral, 97', 44236545, 39389900),
(6, 'Ricardo Santos', 'Trav. Hum, 10', 98789878, NULL)
GO

INSERT INTO tipo_mercadoria (codigo, nome) VALUES
(10001, 'Pães'),
(10002, 'Frios'),
(10003, 'Bolacha'),
(10004, 'Clorados'),
(10005, 'Frutas'),
(10006, 'Esponjas'),
(10007, 'Massas'),
(10008, 'Molhos')
GO

INSERT INTO corredor (codigo, tipo, nome) VALUES
(101, 10001, 'Padaria'),
(102, 10002, 'Calçados'),
(103, 10003, 'Biscoitos'),
(104, 10004, 'Limpeza'),
(105, NULL, NULL),
(106, NULL, NULL),
(107, 10007, 'Congelados')
GO

INSERT INTO mercadoria (codigo, nome, corredor, tipo, valor) VALUES
(1001, 'Pão de Forma', 101, 10001, 3.5),
(1002, 'Presunto', 101, 10002, 2.0),
(1003, 'Cream Cracker', 103, 10003, 4.5),
(1004, 'Água Sanitária', 104, 10004, 6.5),
(1005, 'Maçã', 105, 10005, 0.9),
(1006, 'Palha de Aço', 106, 10006, 1.3),
(1007, 'Lasanha', 107, 10007, 9.7)
GO
SELECT * FROM mercadoria

INSERT INTO compra (nota_fiscal, codigo_cliente, valor) VALUES
(1234, 2, 200),
(2345, 4, 156),
(3456, 6, 354),
(4567, 3, 19)
GO

/*
Pede-se:
Valor da Compra de Luis Paulo
*/
SELECT SUM(co.valor) AS valor_total_compra
FROM cliente AS cl
LEFT JOIN compra AS co ON cl.codigo = co.codigo_cliente
WHERE cl.nome = 'Luis Paulo'

/*
Valor da Compra de Marcos Henrique
*/
SELECT SUM(co.valor) AS valor_total_compra
FROM cliente AS cl
LEFT JOIN compra AS co ON cl.codigo = co.codigo_cliente
WHERE cl.nome = 'Marcos Henrique'

/*
Endereço e telefone do comprador de Nota Fiscal = 4567
*/
SELECT cl.endereco, cl.telefone
FROM cliente AS cl
JOIN compra AS co ON cl.codigo = co.codigo_cliente
WHERE co.nota_fiscal = 4567

/*
"Valor da mercadoria cadastrada do tipo "" Pães"""
*/
SELECT m.valor
FROM mercadoria AS m
LEFT JOIN tipo_mercadoria AS tm ON m.tipo = tm.codigo
WHERE tm.nome = 'Pães'

/*
Nome do corredor onde está a Lasanha
*/
SELECT c.nome AS nome_corredor
FROM corredor AS c
JOIN mercadoria AS m ON c.codigo = m.corredor
WHERE m.nome = 'Lasanha'

/*
Nome do corredor onde estão os clorados
*/
SELECT c.nome AS nome_corredor
FROM corredor AS c
JOIN tipo_mercadoria AS tm ON c.tipo = tm.codigo
WHERE tm.nome = 'Clorados'