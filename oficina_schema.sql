-- BANCO DE DADOS OFICINA MECÂNICA

DROP DATABASE IF EXISTS oficina;
CREATE DATABASE oficina;
USE oficina;

-- CRIAÇÃO DAS TABELAS

-- Tabela Cliente
CREATE TABLE cliente(
    idCliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    CPF CHAR(11),
    CNPJ CHAR(14),
    telefone VARCHAR(15) NOT NULL,
    endereco VARCHAR(150),
    tipoCliente ENUM('PF', 'PJ') NOT NULL,
    CONSTRAINT unique_cpf_cliente UNIQUE (CPF),
    CONSTRAINT unique_cnpj_cliente UNIQUE (CNPJ),
    CONSTRAINT check_tipo_cliente CHECK (
        (tipoCliente = 'PF' AND CPF IS NOT NULL AND CNPJ IS NULL) OR
        (tipoCliente = 'PJ' AND CNPJ IS NOT NULL AND CPF IS NULL)
    )
);

-- Tabela Veículo
CREATE TABLE veiculo(
    idVeiculo INT AUTO_INCREMENT PRIMARY KEY,
    idCliente INT NOT NULL,
    placa VARCHAR(10) NOT NULL,
    modelo VARCHAR(50) NOT NULL,
    marca VARCHAR(30) NOT NULL,
    ano INT,
    CONSTRAINT unique_placa UNIQUE (placa),
    CONSTRAINT fk_veiculo_cliente FOREIGN KEY (idCliente) REFERENCES cliente(idCliente)
);

-- Tabela Mecânico
CREATE TABLE mecanico(
    idMecanico INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    endereco VARCHAR(150),
    especialidade VARCHAR(50)
);

-- Tabela Equipe
CREATE TABLE equipe(
    idEquipe INT AUTO_INCREMENT PRIMARY KEY,
    nomeEquipe VARCHAR(50) NOT NULL,
    descricao VARCHAR(100)
);

-- Tabela Mecânico por Equipe
CREATE TABLE mecanicoEquipe(
    idMecanico INT,
    idEquipe INT,
    PRIMARY KEY (idMecanico, idEquipe),
    CONSTRAINT fk_me_mecanico FOREIGN KEY (idMecanico) REFERENCES mecanico(idMecanico),
    CONSTRAINT fk_me_equipe FOREIGN KEY (idEquipe) REFERENCES equipe(idEquipe)
);

-- Tabela Ordem de Serviço
CREATE TABLE ordemServico(
    idOS INT AUTO_INCREMENT PRIMARY KEY,
    idVeiculo INT NOT NULL,
    idEquipe INT,
    dataEmissao DATE NOT NULL,
    dataConclusao DATE,
    statusOS ENUM('Aberta', 'Em Andamento', 'Concluída', 'Cancelada') DEFAULT 'Aberta',
    valorTotal DECIMAL(10,2) DEFAULT 0,
    CONSTRAINT fk_os_veiculo FOREIGN KEY (idVeiculo) REFERENCES veiculo(idVeiculo),
    CONSTRAINT fk_os_equipe FOREIGN KEY (idEquipe) REFERENCES equipe(idEquipe)
);

-- Tabela Serviço
CREATE TABLE servico(
    idServico INT AUTO_INCREMENT PRIMARY KEY,
    descricao VARCHAR(100) NOT NULL,
    valorMaoObra DECIMAL(10,2) NOT NULL
);

-- Tabela Serviço por OS
CREATE TABLE servicoOS(
    idOS INT,
    idServico INT,
    quantidade INT DEFAULT 1,
    valorCobrado DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (idOS, idServico),
    CONSTRAINT fk_sos_os FOREIGN KEY (idOS) REFERENCES ordemServico(idOS),
    CONSTRAINT fk_sos_servico FOREIGN KEY (idServico) REFERENCES servico(idServico)
);

-- Tabela Peça
CREATE TABLE peca(
    idPeca INT AUTO_INCREMENT PRIMARY KEY,
    nomePeca VARCHAR(100) NOT NULL,
    valorPeca DECIMAL(10,2) NOT NULL,
    estoque INT DEFAULT 0
);

-- Tabela Peça por OS
CREATE TABLE pecaOS(
    idOS INT,
    idPeca INT,
    quantidade INT DEFAULT 1,
    valorCobrado DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (idOS, idPeca),
    CONSTRAINT fk_pos_os FOREIGN KEY (idOS) REFERENCES ordemServico(idOS),
    CONSTRAINT fk_pos_peca FOREIGN KEY (idPeca) REFERENCES peca(idPeca)
);