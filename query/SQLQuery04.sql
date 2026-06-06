USE master
GO
CREATE DATABASE revisao_ex04
GO
USE revisao_ex04
GO

CREATE TABLE cliente (
    cpf VARCHAR(11),
    nome VARCHAR(80) NOT NULL,
    telefone INT

    CONSTRAINT pk_cliente PRIMARY KEY (cpf)
)
GO

CREATE TABLE fornecedor (
    id INT,
    nome VARCHAR(80) NOT NULL,
    logradouro VARCHAR(80) NOT NULL,
    numero INT NOT NULL,
    complemento VARCHAR(20) NOT NULL,
    cidade VARCHAR(20) NOT NULL

    CONSTRAINT pk_forncedor PRIMARY KEY (id)
)
GO

CREATE TABLE produto (
    codigo INT,
    descricao VARCHAR(100) NOT NULL,
    fornecedor INT,
    preco DECIMAL(6,2) NOT NULL

    CONSTRAINT pk_produto PRIMARY KEY (codigo)
    CONSTRAINT fk_produto_fornecedor FOREIGN KEY (fornecedor) REFERENCES fornecedor(id)
)
GO

CREATE TABLE venda (
    codigo INT,
    produto INT,
    cliente VARCHAR(11),
    quantidade INT NOT NULL,
    valor_total DECIMAL(7,2) NOT NULL,
    data_venda DATE NOT NULL

    CONSTRAINT pk_venda PRIMARY KEY (codigo, produto, cliente, data_venda)
    CONSTRAINT fk_venda_produto FOREIGN KEY (produto) REFERENCES produto(codigo)
)
GO

INSERT INTO cliente (cpf, nome, telefone) VALUES
('34578909290', 'Julio Cesar', 82736541),
('25186533710', 'Maria Antonia', 87652314),
('87627315416', 'Luiz Carlos', 61289012),
('79182639800', 'Paulo Cesar', 90765273)
GO

INSERT INTO fornecedor (id, nome, logradouro, numero, complemento, cidade) VALUES
(1, 'LG', 'Rod. Bandeirantes', 70000, 'Km 70', 'Itapeva'),
(2, 'Asus', 'Av. Nações Unidas', 10206, 'Sala 225', 'São Paulo'),
(3, 'AMD', 'Av. Nações Unidas', 10206, 'Sala 1095', 'São Paulo'),
(4, 'Leadership', 'Av. Nações Unidas', 10206, 'Sala 87', 'São Paulo'),
(5, 'Inno', 'Av. Nações Unidas', 10206, 'Sala 34', 'São Paulo')
GO

INSERT INTO produto (codigo, descricao, fornecedor, preco) VALUES
(1, 'Monitor 19 pol.', 1, 449.99),
(2, 'Netbook 1GB Ram 4 Gb HD', 2, 699.99),
(3, 'Gravador de DVD - Sata', 1, 99.99),
(4, 'Leitor de CD', 1, 49.99),
(5, 'Processador - Phenom X3 - 2.1GHz', 3, 349.99),
(6, 'Mouse', 4, 19.99),
(7, 'Teclado', 4, 25.99),
(8, 'Placa de Video - Nvidia 9800 GTX - 256MB/256 bits', 5, 599.99)
GO

INSERT INTO venda (codigo, produto, cliente, quantidade, valor_total, data_venda) VALUES
(1, 1, '25186533710', 1, 449.99, '9/3/2020'),
(1, 4, '25186533710', 1, 49.99, '9/3/2020'),
(1, 5, '25186533710', 1, 349.99, '9/3/2020'),
(2, 6, '79182639800', 4, 79.96, '9/6/2020'),
(3, 8, '87627315416', 1, 599.99, '9/6/2020'),
(3, 3, '87627315416', 1, 99.99, '9/6/2020'),
(3, 7, '87627315416', 1, 25.99, '9/6/2020'),
(4, 2, '34578909290', 2, 1399.98, '9/8/2020')
GO

/*
Consultar no formato dd/mm/aaaa:
Data da Venda 4
*/
SELECT CONVERT(VARCHAR, data_venda, 103) AS data_venda
FROM venda
WHERE codigo = 4

/*
Inserir na tabela Fornecedor, a coluna Telefone
e os seguintes dados:
1   7216-5371
2   8715-3738
4   3654-6289
*/
ALTER TABLE fornecedor
ADD telefone VARCHAR(9)
GO

UPDATE fornecedor
SET telefone = CASE
    WHEN id = 1 THEN '7216-5371'
    WHEN id = 2 THEN '8715-3738'
    WHEN id = 3 THEN '3654-6289'
END
WHERE id IN (1, 2, 3)

/*
Consultar por ordem alfabética de nome, o nome, o enderço concatenado e o telefone de todos os fornecedores
*/
SELECT
    nome,
    logradouro + ', ' + CAST(numero AS VARCHAR) + ' - ' + complemento AS endereco_completo,
    telefone
FROM fornecedor
ORDER BY nome

/*
Consultar:
Produto, quantidade e valor total do comprado[sic] por Julio Cesar
*/
SELECT
    produto,
    quantidade,
    valor_total
FROM venda
WHERE cliente = (
    SELECT cpf
    FROM cliente
    WHERE nome = 'Julio Cesar'
)

/*
Data, no formato dd/mm/aaaa e valor total do produto comprado por  Paulo Cesar
*/
SELECT
    CONVERT(VARCHAR, data_venda, 103) AS data_venda,
    valor_total
FROM venda
WHERE cliente = (
    SELECT cpf
    FROM cliente
    WHERE nome = 'Paulo Cesar'
)

/*
Consultar, em ordem decrescente, o nome e o preço de todos os produtos. O preço dos produtos já deve sair com R$ antes do valor
*/
SELECT
    descricao,
    'R$ ' + CAST(preco AS VARCHAR) AS valor
FROM produto
ORDER BY preco DESC