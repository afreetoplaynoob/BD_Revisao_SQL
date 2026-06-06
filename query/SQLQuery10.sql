USE master
GO
CREATE DATABASE revisao_ex10
GO
USE revisao_ex10
GO

CREATE TABLE medicamento (
    codigo INT, 
    nome VARCHAR(100) NOT NULL,
    apresentacao VARCHAR(100) NOT NULL,
    unidade_cadastro VARCHAR(50) NOT NULL,
    preco_proposto DECIMAL(6,3) NOT NULL

    CONSTRAINT pk_medicamento PRIMARY KEY (codigo)
)
GO

CREATE TABLE cliente (
    cpf VARCHAR(11),
    nome VARCHAR(80) NOT NULL,
    rua VARCHAR(80) NOT NULL,
    numero INT NOT NULL,
    bairro VARCHAR(30) NOT NULL,
    telefone VARCHAR(8) NOT NULL

    CONSTRAINT pk_cliente PRIMARY KEY (cpf)
)
GO

CREATE TABLE venda (
    nota_fiscal INT,
    cpf_cliente VARCHAR(11),
    codigo_medicamento INT,
    quantidade INT NOT NULL,
    valor_total DECIMAL(6,3) NOT NULL,
    data_venda DATE NOT NULL

    CONSTRAINT pk_venda PRIMARY KEY (nota_fiscal, cpf_cliente, codigo_medicamento)
    CONSTRAINT fk_venda_cliente FOREIGN KEY (cpf_cliente) REFERENCES cliente(cpf),
    CONSTRAINT fk_venda_medicamento FOREIGN KEY (codigo_medicamento) REFERENCES medicamento(codigo)
)
GO

INSERT INTO medicamento (codigo, nome, apresentacao, unidade_cadastro, preco_proposto) VALUES
(1, 'Acetato de medroxiprogesterona', '150 mg/ml', 'Ampola', 6.700),
(2, 'Aciclovir', '200mg/comp.', 'Comprimido', 0.280),
(3, 'Ácido Acetilsalicílico', '500mg/comp.', 'Comprimido', 0.035),
(4, 'Ácido Acetilsalicílico', '100mg/comp.', 'Comprimido', 0.030),
(5, 'Ácido Fólico', '5mg/comp.', 'Comprimido', 0.054),
(6, 'Albendazol', '400mg/comp. mastigável', 'Comprimido', 0.560),
(7, 'Alopurinol', '100mg/comp.', 'Comprimido', 0.080),
(8, 'Amiodarona', '200mg/comp.', 'Comprimido', 0.200),
(9, 'Amitriptilina(Cloridrato)', '25mg/comp.', 'Comprimido', 0.220),
(10, 'Amoxicilina', '500mg/cáps.', 'Cápsula', 0.190)
GO

INSERT INTO cliente (cpf, nome, rua, numero, bairro, telefone) VALUES
('34390898700', 'Maria Zélia', 'Anhaia', 65, 'Barra Funda', '92103762'),
('21345986290', 'Roseli Silva', 'Xv. De Novembro', 987, 'Centro', '82198763'),
('86927981825', 'Carlos Campos', 'Voluntários da Pátria', 1276, 'Santana', '98172361'),
('31098120900', 'João Perdizes', 'Carlos de Campos', 90, 'Pari', '61982371')
GO

INSERT INTO venda (nota_fiscal, cpf_cliente, codigo_medicamento, quantidade, valor_total, data_venda) VALUES
(31501, '86927981825', 10, 3, 0.57, '2020-11-01'),
(31501, '86927981825', 2, 10, 2.8, '2020-11-01'),
(31501, '86927981825', 5, 30, 1.05, '2020-11-01'),
(31501, '86927981825', 8, 30, 6.6, '2020-11-01'),
(31502, '34390898700', 8, 15, 3, '2020-11-01'),
(31502, '34390898700', 2, 10, 2.8, '2020-11-01'),
(31502, '34390898700', 9, 10, 2.2, '2020-11-01'),
(31503, '31098120900', 1, 20, 134, '2020-11-02')
GO

/*
Consultar

Nome, apresentação, unidade e valor unitário dos remédios que ainda não foram vendidos. Caso a unidade de cadastro seja comprimido, mostrar Comp.
*/
SELECT
    nome,
    apresentacao,
    CASE
        WHEN unidade_cadastro = 'Comprimido' THEN 'Comp.'
        ELSE unidade_cadastro
    END AS unidade,
    preco_proposto AS valor_unitario
FROM medicamento AS m
LEFT OUTER JOIN venda AS v ON m.codigo = v.codigo_medicamento
WHERE v.codigo_medicamento IS NULL

/*
Nome dos clientes que compraram Amiodarona
*/
SELECT c.nome
FROM cliente AS c
JOIN venda AS v ON c.cpf = v.cpf_cliente
JOIN medicamento AS m ON v.codigo_medicamento = m.codigo
WHERE m.nome = 'Amiodarona'

/*
CPF do cliente, endereço concatenado, nome do medicamento (como nome de remédio),  apresentação do remédio, unidade, preço proposto,
quantidade vendida e valor total dos remédios vendidos a Maria Zélia
*/
SELECT 
    c.cpf,
    CONCAT(c.rua, ', ', c.numero, ' - ', c.bairro) AS endereco_concatenado,
    m.nome AS nome_de_remedio,
    m.apresentacao AS apresentacao_remedio,
    m.unidade_cadastro AS unidade,
    m.preco_proposto,
    v.quantidade AS quantidade_vendida,
    v.valor_total
FROM cliente AS c
JOIN venda AS v ON c.cpf = v.cpf_cliente
JOIN medicamento AS m ON v.codigo_medicamento = m.codigo
WHERE c.nome = 'Maria Zélia'

/*
Data de compra, convertida, de Carlos Campos
*/
SELECT CONVERT(VARCHAR, v.data_venda, 103) AS data_compra
FROM venda AS v 
JOIN cliente AS c ON v.cpf_cliente = c.cpf
WHERE c.nome = 'Carlos Campos'

/*
Alterar o nome da  Amitriptilina(Cloridrato) para Cloridrato de Amitriptilina
*/
UPDATE medicamento
SET nome = 'Cloridrato de Amitriptilina'
WHERE nome = 'Amitriptilina(Cloridrato)'

SELECT *
FROM medicamento
WHERE nome = 'Cloridrato de Amitriptilina'