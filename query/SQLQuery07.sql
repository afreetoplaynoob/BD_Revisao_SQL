USE master
GO
CREATE DATABASE revisao_ex07
GO
USE revisao_ex07
GO

/*
Pede-se: (Quando o endereço concatenado não tiver número, colocar só o logradouro e o país, quando tiver colocar, também o número)
Nota: (CPF deve vir sempre mascarado no formato XXX.XXX.XXX-XX e RG Sempre com um traçao antes do último dígito (Algo como XXXXXXXX-X), mas alguns tem 8 e outros 9 dígitos)

FK: Cliente em Pedido - Fornecedor em Mercadoria
*/

CREATE TABLE cliente (
    rg VARCHAR(9) NOT NULL,
    cpf VARCHAR(11) UNIQUE,
    nome VARCHAR(80) NOT NULL,
    logradouro VARCHAR(30) NOT NULL,
    numero INT NOT NULL

    CONSTRAINT pk_cliente PRIMARY KEY (rg)
)
GO

CREATE TABLE pedido (
    nota_fiscal INT NOT NULL,
    valor INT NOT NULL,
    data_pedido DATE NOT NULL,
    rg_cliente VARCHAR(9) NOT NULL

    CONSTRAINT fk_pedido_cliente FOREIGN KEY (rg_cliente) REFERENCES cliente(rg)
)
GO

CREATE TABLE fornecedor (
    codigo INT NOT NULL,
    nome VARCHAR(80) NOT NULL,
    logradouro VARCHAR(80) NOT NULL,
    numero INT,
    pais CHAR(3) NOT NULL,
    area INT NOT NULL,
    telefone VARCHAR(10),
    cnpj VARCHAR(13),
    cidade VARCHAR(80),
    transporte VARCHAR(50),
    moeda VARCHAR(5) NOT NULL

    CONSTRAINT pk_fornecedor PRIMARY KEY (codigo)
)

CREATE TABLE mercadoria (
    codigo INT NOT NULL,
    descricao VARCHAR(80) NOT NULL,
    preco INT NOT NULL,
    qtd INT NOT NULL,
    cod_fornecedor INT NOT NULL

    CONSTRAINT fk_mercadoria_fornecedor FOREIGN KEY (cod_fornecedor) REFERENCES fornecedor(codigo)
)
GO

INSERT INTO cliente (rg, cpf, nome, logradouro, numero) VALUES
('29531844', '34519878040', 'Luiz André', 'R. Astorga', 500),
('13514996x', '84984285630', 'Maria Luiza', 'R. Piauí', 174),
('121985541', '23354997310', 'Ana Barbara', 'Av. Jaceguai', 1141),
('23987746x', '43587669920', 'Marcos Alberto', 'R. Quinze', 22)
GO

INSERT INTO pedido (nota_fiscal, valor, data_pedido, rg_cliente) VALUES
(1001, 754, '2018-04-01', '121985541'),
(1002, 350, '2018-04-02', '121985541'),
(1003, 30, '2018-04-02', '29531844'),
(1004, 1500, '2018-04-03', '13514996x')
GO

INSERT INTO fornecedor (codigo, nome, logradouro, numero, pais, area, telefone, cnpj, cidade, transporte, moeda) VALUES
(1, 'Clone', 'Av. Nações Unidas', 12000, 'BR', 55, '1141487000', NULL, 'São Paulo', NULL, 'R$'),
(2, 'Logitech', '28th Street', 100, 'USA', 1, '2127695100', NULL, NULL, 'Avião', 'US$'),
(3, 'LG', 'Rod. Castello Branco', NULL, 'BR', 55, '800664400', '4159978100001', 'Sorocaba', NULL, 'R$'),
(4, 'PcChips', 'Ponte da Amizade', NULL, 'PY', 595, NULL, NULL, NULL, 'Navio', 'US$')
GO

INSERT INTO mercadoria (codigo, descricao, preco, qtd, cod_fornecedor) VALUES
(10, 'Mouse', 24, 30, 1),
(11, 'Teclado', 50, 20, 1),
(12, 'Cx. De Som', 30, 8, 2),
(13, 'Monitor 17', 350, 4, 3),
(14, 'Notebook', 1500, 7, 4)
GO

/*
Consultar 10% de desconto no pedido 1003
*/
SELECT
    nota_fiscal,
    valor * 0.1 AS desconto
FROM pedido
WHERE nota_fiscal = 1003

/*
Consultar 5% de desconto em pedidos com valor maior de R$700,00
*/
SELECT valor * 0.05 AS desconto
FROM pedido
WHERE valor > 700.00

/*
Consultar e atualizar aumento de 20% no valor de marcadorias com estoque menor de 10
*/
SELECT 
    codigo, 
    descricao,
    (preco * 1.20) AS preco_com_aumento, 
    qtd
FROM mercadoria
WHERE qtd < 10

/*
Data e valor dos pedidos do Luiz
*/
SELECT 
    p.data_pedido,
    p.valor
FROM pedido p
INNER JOIN cliente c ON p.rg_cliente = c.rg
WHERE c.nome LIKE 'Luiz%'

/*
CPF, Nome e endereço concatenado do cliente de nota 1004
*/
SELECT 
    SUBSTRING(c.cpf, 1, 3) + '.' + SUBSTRING(c.cpf, 4, 3) + '.' + SUBSTRING(c.cpf, 7, 3) + '-' + SUBSTRING(c.cpf, 10, 2) AS cpf_mascarado,
    c.nome,
    CASE 
        WHEN c.numero IS NULL THEN c.logradouro + ' - Brasil'
        ELSE c.logradouro + ', ' + CAST(c.numero AS VARCHAR) + ' - Brasil'
    END AS endereco_concatenado
FROM cliente c
INNER JOIN pedido p ON c.rg = p.rg_cliente
WHERE p.nota_fiscal = 1004

/*
País e meio de transporte da Cx. De som
*/
SELECT 
    f.pais,
    f.transporte
FROM mercadoria m
INNER JOIN fornecedor f ON m.cod_fornecedor = f.codigo
WHERE m.descricao = 'Cx. De Som'

/*
Nome e Quantidade em estoque dos produtos fornecidos pela Clone
*/
SELECT 
    m.descricao AS nome_produto,
    m.qtd
FROM mercadoria m
INNER JOIN fornecedor f ON m.cod_fornecedor = f.codigo
WHERE f.nome = 'Clone'

/*
Endereço concatenado e telefone dos fornecedores do monitor. (Telefone brasileiro (XX)XXXX-XXXX ou XXXX-XXXXXX (Se for 0800), Telefone Americano (XXX)XXX-XXXX)
*/
SELECT 
    CASE 
        WHEN f.numero IS NULL THEN f.logradouro + ' - ' + f.pais
        ELSE f.logradouro + ', ' + CAST(f.numero AS VARCHAR) + ' - ' + f.pais
    END AS endereco_concatenado,
    CASE 
        WHEN f.pais = 'BR' AND f.telefone LIKE '800%' THEN '0800-' + SUBSTRING(f.telefone, 4, 6)
        WHEN f.pais = 'BR' THEN '(' + SUBSTRING(f.telefone, 1, 2) + ')' + SUBSTRING(f.telefone, 3, 4) + '-' + SUBSTRING(f.telefone, 7, 4)
        WHEN f.pais = 'USA' THEN '(' + SUBSTRING(f.telefone, 1, 3) + ')' + SUBSTRING(f.telefone, 4, 3) + '-' + SUBSTRING(f.telefone, 7, 4)
        ELSE 'Sem Telefone / Outro'
    END AS telefone_formatado
FROM mercadoria m
INNER JOIN fornecedor f ON m.cod_fornecedor = f.codigo
WHERE m.descricao LIKE 'Monitor%'

/*
Tipo de moeda que se compra o notebook
*/
SELECT 
    f.moeda
FROM mercadoria m
INNER JOIN fornecedor f ON m.cod_fornecedor = f.codigo
WHERE m.descricao = 'Notebook'

/*
Considerando que hoje é 03/02/2019, há quantos dias foram feitos os pedidos e, criar uma coluna que escreva Pedido antigo para pedidos feitos há mais de 6 meses e pedido recente para os outros
*/
SELECT 
    nota_fiscal,
    data_pedido,
    DATEDIFF(DAY, data_pedido, '2019-02-03') AS dias_decorridos,
    CASE 
        WHEN DATEDIFF(M, data_pedido, '2019-02-03') > 6 THEN 'Pedido antigo'
        ELSE 'Pedido recente'
    END AS status_pedido
FROM pedido

/*
Nome e Quantos pedidos foram feitos por cada cliente
*/
SELECT 
    c.nome,
    COUNT(p.nota_fiscal) AS quantidade_pedidos
FROM cliente c
LEFT JOIN pedido p ON c.rg = p.rg_cliente
GROUP BY c.nome

/*
RG,CPF,Nome e Endereço dos cliente cadastrados que Não Fizeram pedidos
*/
SELECT 
    SUBSTRING(c.rg, 1, LEN(c.rg) - 1) + '-' + SUBSTRING(c.rg, LEN(c.rg), 1) AS rg_mascarado,
    SUBSTRING(c.cpf, 1, 3) + '.' + SUBSTRING(c.cpf, 4, 3) + '.' + SUBSTRING(c.cpf, 7, 3) + '-' + SUBSTRING(c.cpf, 10, 2) AS cpf_mascarado,
    c.nome,
    CASE 
        WHEN c.numero IS NULL THEN c.logradouro + ' - Brasil'
        ELSE c.logradouro + ', ' + CAST(c.numero AS VARCHAR) + ' - Brasil'
    END AS endereco_concatenado
FROM cliente c
LEFT JOIN pedido p ON c.rg = p.rg_cliente
WHERE p.nota_fiscal IS NULL