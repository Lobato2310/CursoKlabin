-- criar banco de dados ecommerce

DROP DATABASE IF EXISTS ecommerce;
CREATE DATABASE ecommerce;
USE ecommerce;


-- Tabela Cliente
CREATE TABLE cliente(
    idCliente INT AUTO_INCREMENT PRIMARY KEY,
    Fname VARCHAR(50),
    Minit CHAR(3),
    Lname VARCHAR(50),
    CPF CHAR(11),
    CNPJ CHAR(14),
    endereco VARCHAR(100),
    tipoCliente ENUM('PF', 'PJ') NOT NULL,
    CONSTRAINT unique_cpf_cliente UNIQUE (CPF),
    CONSTRAINT unique_cnpj_cliente UNIQUE (CNPJ),
    CONSTRAINT check_tipo_cliente CHECK (
        (tipoCliente = 'PF' AND CPF IS NOT NULL AND CNPJ IS NULL) OR
        (tipoCliente = 'PJ' AND CNPJ IS NOT NULL AND CPF IS NULL)
    )
);

-- Tabela Produto
CREATE TABLE produto(
    idProduto INT AUTO_INCREMENT PRIMARY KEY,
    nomeProduto VARCHAR(100) NOT NULL,
    classificacaoKids BOOLEAN DEFAULT FALSE,
    categoria ENUM('Eletrônico', 'Vestimenta', 'Brinquedo', 'Alimentos') NOT NULL,
    avaliacao FLOAT DEFAULT 0,
    tamanho VARCHAR(10)
);

-- Tabela Pedido
CREATE TABLE pedido(
    idPedido INT AUTO_INCREMENT PRIMARY KEY,
    idCliente INT NOT NULL,
    statusPedido ENUM('Cancelado', 'Confirmado', 'Em Processamento') DEFAULT 'Em Processamento',
    descricao VARCHAR(255),
    frete FLOAT DEFAULT 10,
    dataPedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (idCliente) REFERENCES cliente(idCliente)
);

-- Tabela Pagamento
CREATE TABLE pagamento(
    idPagamento INT AUTO_INCREMENT PRIMARY KEY,
    idPedido INT NOT NULL,
    tipoPagamento ENUM('Boleto', 'Cartão', 'Pix', 'Dinheiro') NOT NULL,
    valorPagamento FLOAT NOT NULL,
    CONSTRAINT fk_pagamento_pedido FOREIGN KEY (idPedido) REFERENCES pedido(idPedido)
);

-- Tabela Entrega
CREATE TABLE entrega(
    idEntrega INT AUTO_INCREMENT PRIMARY KEY,
    idPedido INT NOT NULL,
    statusEntrega ENUM('Preparando', 'Em Trânsito', 'Entregue', 'Cancelada') DEFAULT 'Preparando',
    codigoRastreio VARCHAR(50),
    dataEnvio DATE,
    dataEntrega DATE,
    CONSTRAINT fk_entrega_pedido FOREIGN KEY (idPedido) REFERENCES pedido(idPedido)
);

-- Tabela Estoque
CREATE TABLE estoque(
    idEstoque INT AUTO_INCREMENT PRIMARY KEY,
    localizacao VARCHAR(100) NOT NULL,
    quantidade INT DEFAULT 0
);

-- Tabela Fornecedor
CREATE TABLE fornecedor(
    idFornecedor INT AUTO_INCREMENT PRIMARY KEY,
    razaoSocial VARCHAR(100) NOT NULL,
    CNPJ CHAR(14) NOT NULL,
    contato VARCHAR(15) NOT NULL,
    CONSTRAINT unique_cnpj_fornecedor UNIQUE(CNPJ)
);

-- Tabela Vendedor
CREATE TABLE vendedor(
    idVendedor INT AUTO_INCREMENT PRIMARY KEY,
    razaoSocial VARCHAR(100) NOT NULL,
    nomeFantasia VARCHAR(100),
    CNPJ CHAR(14),
    CPF CHAR(11),
    localizacao VARCHAR(100),
    contato VARCHAR(15) NOT NULL,
    CONSTRAINT unique_cnpj_vendedor UNIQUE (CNPJ),
    CONSTRAINT unique_cpf_vendedor UNIQUE (CPF)
);

-- Tabela Produto por Vendedor
CREATE TABLE produtoVendedor(
    idVendedor INT,
    idProduto INT,
    quantidade INT DEFAULT 1,
    PRIMARY KEY (idVendedor, idProduto),
    CONSTRAINT fk_pv_vendedor FOREIGN KEY (idVendedor) REFERENCES vendedor(idVendedor),
    CONSTRAINT fk_pv_produto FOREIGN KEY (idProduto) REFERENCES produto(idProduto)
);

-- Tabela Produto por Pedido
CREATE TABLE produtoPedido(
    idProduto INT,
    idPedido INT,
    quantidade INT DEFAULT 1,
    valorUnitario FLOAT NOT NULL,
    PRIMARY KEY (idProduto, idPedido),
    CONSTRAINT fk_pp_produto FOREIGN KEY (idProduto) REFERENCES produto(idProduto),
    CONSTRAINT fk_pp_pedido FOREIGN KEY (idPedido) REFERENCES pedido(idPedido)
);

-- Tabela Produto em Estoque
CREATE TABLE produtoEstoque(
    idEstoque INT,
    idProduto INT,
    quantidade INT DEFAULT 0,
    PRIMARY KEY (idEstoque, idProduto),
    CONSTRAINT fk_pe_estoque FOREIGN KEY (idEstoque) REFERENCES estoque(idEstoque),
    CONSTRAINT fk_pe_produto FOREIGN KEY (idProduto) REFERENCES produto(idProduto)
);

-- Tabela Produto por Fornecedor
CREATE TABLE produtoFornecedor(
    idFornecedor INT,
    idProduto INT,
    quantidade INT DEFAULT 0,
    PRIMARY KEY (idFornecedor, idProduto),
    CONSTRAINT fk_pf_fornecedor FOREIGN KEY (idFornecedor) REFERENCES fornecedor(idFornecedor),
    CONSTRAINT fk_pf_produto FOREIGN KEY (idProduto) REFERENCES produto(idProduto)
);