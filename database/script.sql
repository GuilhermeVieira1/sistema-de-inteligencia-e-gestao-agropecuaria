-- =====================================================================
-- SIGA - Sistema de Inteligência e Gestão Agropecuária
-- Script de Projeto Físico de Banco de Dados
-- Disciplina: Projeto de Banco de Dados
-- Autor: Guilherme Vieira Cardoso Barnabé
-- SGBD: MySQL 8.0
-- =====================================================================

DROP DATABASE IF EXISTS siga;
CREATE DATABASE siga;
USE siga;

-- =====================================================================
-- 1. TABELAS DE DOMÍNIO / APOIO (entidades fortes/independentes)
-- =====================================================================

CREATE TABLE MUNICIPIO (
    id_municipio    INT AUTO_INCREMENT PRIMARY KEY,
    nome            VARCHAR(100) NOT NULL,
    uf              CHAR(2) NOT NULL
);

CREATE TABLE CONDICAO_LEGAL_PRODUTOR (
    id_condicao_legal INT AUTO_INCREMENT PRIMARY KEY,
    descricao ENUM('produtor individual','casal','cooperativa','governo','outra condição') NOT NULL UNIQUE
);

-- =====================================================================
-- 2. ENTIDADE CENTRAL
-- =====================================================================

CREATE TABLE ESTABELECIMENTO_AGROPECUARIO (
    id_estabelecimento 			INT AUTO_INCREMENT PRIMARY KEY,
    id_municipio        		INT NOT NULL,
    id_condicao_legal       	INT NOT NULL,
    nome                    	VARCHAR(150) NOT NULL,
    area_total              	DECIMAL(10,2) NOT NULL,
    unidade_medida_area     	VARCHAR(20) NOT NULL DEFAULT 'hectares',
    possui_acesso_internet  	BOOLEAN NOT NULL DEFAULT FALSE,
    possui_energia_eletrica 	BOOLEAN NOT NULL DEFAULT FALSE,
    possui_dap              	BOOLEAN NOT NULL DEFAULT FALSE,
    observacoes             	VARCHAR(255),
    CONSTRAINT fk_estabelecimento_municipio
        FOREIGN KEY (id_municipio) REFERENCES MUNICIPIO (id_municipio)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_estabelecimento_condicao_legal
        FOREIGN KEY (id_condicao_legal) REFERENCES CONDICAO_LEGAL_PRODUTOR (id_condicao_legal)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- =====================================================================
-- 3. ENTIDADES FRACAS 1:1 (Produtor e Mão de Obra)
-- =====================================================================

CREATE TABLE PRODUTOR (
    id_produtor         	INT AUTO_INCREMENT PRIMARY KEY,
    id_estabelecimento  	INT NOT NULL UNIQUE,
    sexo                	ENUM('masculino','feminino') NOT NULL,
    idade               	TINYINT UNSIGNED NOT NULL,
    cor_raca            	ENUM('branca','preta','amarela','parda','indígena') NOT NULL,
    escolaridade        	VARCHAR(80) NOT NULL,
    CONSTRAINT fk_produtor_estabelecimento
        FOREIGN KEY (id_estabelecimento) REFERENCES ESTABELECIMENTO_AGROPECUARIO (id_estabelecimento)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE MAO_DE_OBRA (
    id_mao_obra                            	INT AUTO_INCREMENT PRIMARY KEY,
    id_estabelecimento                     	INT NOT NULL UNIQUE,
    quantidade_trabalhadores_permanentes   	SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    quantidade_trabalhadores_temporarios   	SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    quantidade_familiares                  	SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    indicador_contratacao_servicos         	BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_mao_obra_estabelecimento
        FOREIGN KEY (id_estabelecimento) REFERENCES ESTABELECIMENTO_AGROPECUARIO (id_estabelecimento)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- =====================================================================
-- 4. ENTIDADES FRACAS 1:N (Atividades, Despesas, Financiamentos)
-- =====================================================================

CREATE TABLE ATIVIDADE_PECUARIA (
    id_atividade_pecuaria 		INT AUTO_INCREMENT PRIMARY KEY,
    id_estabelecimento     		INT NOT NULL,
    tipo_rebanho            	ENUM('bovino','suíno','ovino','caprino','aves','outros') NOT NULL,
    efetivo_total           	INT UNSIGNED NOT NULL,
    finalidade_criacao      	ENUM('corte','leite','trabalho') NOT NULL,
    quantidade_vendida      	INT UNSIGNED NOT NULL DEFAULT 0,
    valor_venda             	DECIMAL(12,2) NOT NULL DEFAULT 0,
    producao_leite          	DECIMAL(10,2) DEFAULT NULL COMMENT 'Produção de leite em litros, quando aplicável',
    CONSTRAINT fk_atividade_pecuaria_estabelecimento
        FOREIGN KEY (id_estabelecimento) REFERENCES ESTABELECIMENTO_AGROPECUARIO (id_estabelecimento)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE ATIVIDADE_PRODUCAO_VEGETAL (
    id_atividade_vegetal    	INT AUTO_INCREMENT PRIMARY KEY,
    id_estabelecimento      	INT NOT NULL,
    produto_cultivado       	ENUM('lavoura temporária','lavoura permanente','horticultura','floricultura','outros') NOT NULL,
    area_colhida            	DECIMAL(10,2) NOT NULL,
    quantidade_produzida    	DECIMAL(12,2) NOT NULL,
    quantidade_vendida      	DECIMAL(12,2) NOT NULL DEFAULT 0,
    preco_medio_venda       	DECIMAL(10,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_atividade_vegetal_estabelecimento
        FOREIGN KEY (id_estabelecimento) REFERENCES ESTABELECIMENTO_AGROPECUARIO (id_estabelecimento)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE DESPESAS (
    id_despesa           		INT AUTO_INCREMENT PRIMARY KEY,
    id_estabelecimento   		INT NOT NULL,
    categoria             		ENUM('salários','insumos','energia','transporte','máquinas','outras') NOT NULL,
    valor                 		DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_despesas_estabelecimento
        FOREIGN KEY (id_estabelecimento) REFERENCES ESTABELECIMENTO_AGROPECUARIO (id_estabelecimento)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE FINANCIAMENTOS (
    id_financiamento         	INT AUTO_INCREMENT PRIMARY KEY,
    id_estabelecimento       	INT NOT NULL,
    finalidade_financiamento	VARCHAR(100) NOT NULL,
    agente_financiador        	ENUM('banco','cooperativa','governo','outros') NOT NULL,
    CONSTRAINT fk_financiamentos_estabelecimento
        FOREIGN KEY (id_estabelecimento) REFERENCES ESTABELECIMENTO_AGROPECUARIO (id_estabelecimento)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- =====================================================================
-- 5. ÍNDICES SECUNDÁRIOS (otimização de consultas frequentes)
-- =====================================================================

CREATE INDEX idx_municipio_nome ON MUNICIPIO (nome);
CREATE INDEX idx_estabelecimento_nome ON ESTABELECIMENTO_AGROPECUARIO (nome);
CREATE INDEX idx_estabelecimento_area ON ESTABELECIMENTO_AGROPECUARIO (area_total);
CREATE INDEX idx_atividade_pecuaria_tipo ON ATIVIDADE_PECUARIA (tipo_rebanho);
CREATE INDEX idx_atividade_vegetal_produto ON ATIVIDADE_PRODUCAO_VEGETAL (produto_cultivado);
CREATE INDEX idx_despesas_categoria ON DESPESAS (categoria);
CREATE INDEX idx_financiamentos_agente ON FINANCIAMENTOS (agente_financiador);

-- =====================================================================
-- 6. CARGA DE DADOS DE TESTE
-- =====================================================================

-- ---------------------------------------------------------------------
-- Municípios (10 municípios de MS)
-- ---------------------------------------------------------------------
INSERT INTO MUNICIPIO (id_municipio, nome, uf) VALUES
(1,  'Dourados',               'MS'),
(2,  'Campo Grande',           'MS'),
(3,  'Maracaju',               'MS'),
(4,  'Itaporã',                'MS'),
(5,  'Rio Brilhante',          'MS'),
(6,  'Ponta Porã',             'MS'),
(7,  'Naviraí',                'MS'),
(8,  'Amambai',                'MS'),
(9,  'Caarapó',                'MS'),
(10, 'Dois Irmãos do Buriti',  'MS');

-- ---------------------------------------------------------------------
-- Condição Legal do Produtor (domínio fechado - 5 categorias do enumerado)
-- ---------------------------------------------------------------------
INSERT INTO CONDICAO_LEGAL_PRODUTOR (id_condicao_legal, descricao) VALUES
(1, 'produtor individual'),
(2, 'casal'),
(3, 'cooperativa'),
(4, 'governo'),
(5, 'outra condição');

-- ---------------------------------------------------------------------
-- Estabelecimentos Agropecuários (10 registros)
-- ---------------------------------------------------------------------
INSERT INTO ESTABELECIMENTO_AGROPECUARIO
    (id_estabelecimento, id_municipio, id_condicao_legal, nome, area_total, unidade_medida_area,
     possui_acesso_internet, possui_energia_eletrica, possui_dap, observacoes) VALUES
(1,  1,  1, 'Fazenda Boa Esperança',      120.50, 'hectares', TRUE,  TRUE,  TRUE,  'Produção mista'),
(2,  2,  2, 'Sítio Dois Irmãos',           45.00, 'hectares', TRUE,  TRUE,  FALSE, NULL),
(3,  3,  1, 'Fazenda Santa Luzia',        320.75, 'hectares', FALSE, TRUE,  TRUE,  'Foco em soja'),
(4,  4,  3, 'Cooperativa Agropecuária Sul', 850.00, 'hectares', TRUE, TRUE, TRUE, 'Cooperativa regional'),
(5,  5,  1, 'Fazenda Três Marias',        210.30, 'hectares', TRUE,  TRUE,  FALSE, NULL),
(6,  6,  2, 'Sítio Fronteira Verde',       68.40, 'hectares', FALSE, TRUE,  TRUE,  'Pecuária leiteira'),
(7,  7,  5, 'Estabelecimento Rio Doce',   150.00, 'hectares', TRUE,  FALSE, FALSE, NULL),
(8,  8,  1, 'Fazenda Amambaí Rico',       410.00, 'hectares', TRUE,  TRUE,  TRUE,  NULL),
(9,  9,  2, 'Sítio Caarapó Novo',          32.80, 'hectares', FALSE, TRUE,  FALSE, 'Pequena propriedade'),
(10, 10, 4, 'Assentamento Dois Irmãos',   180.90, 'hectares', TRUE,  TRUE,  TRUE,  'Assentamento rural');

-- ---------------------------------------------------------------------
-- Produtores (1:1 com Estabelecimento - 10 registros)
-- ---------------------------------------------------------------------
INSERT INTO PRODUTOR (id_produtor, id_estabelecimento, sexo, idade, cor_raca, escolaridade) VALUES
(1,  1,  'masculino', 52, 'parda',    'Regular do ensino médio ou 2º grau'),
(2,  2,  'feminino',  47, 'branca',   'Superior de graduação'),
(3,  3,  'masculino', 61, 'branca',   'Antigo primário (elementar)'),
(4,  4,  'masculino', 39, 'preta',    'Técnico de ensino médio ou do 2º grau'),
(5,  5,  'feminino',  55, 'parda',    'Regular do ensino fundamental ou 1º grau'),
(6,  6,  'masculino', 44, 'indígena', 'Educação de jovens e adultos (EJA)'),
(7,  7,  'feminino',  33, 'branca',   'Superior de graduação'),
(8,  8,  'masculino', 58, 'parda',    'Antigo ginasial (médio 1º ciclo)'),
(9,  9,  'feminino',  29, 'amarela',  'Regular do ensino médio ou 2º grau'),
(10, 10, 'masculino', 66, 'preta',    'Nunca frequentou escola');

-- ---------------------------------------------------------------------
-- Mão de Obra (1:1 com Estabelecimento - 10 registros)
-- ---------------------------------------------------------------------
INSERT INTO MAO_DE_OBRA
    (id_mao_obra, id_estabelecimento, quantidade_trabalhadores_permanentes,
     quantidade_trabalhadores_temporarios, quantidade_familiares, indicador_contratacao_servicos) VALUES
(1,  1,  3, 2, 4, TRUE),
(2,  2,  1, 0, 2, FALSE),
(3,  3,  5, 8, 3, TRUE),
(4,  4,  12, 15, 6, TRUE),
(5,  5,  2, 3, 2, FALSE),
(6,  6,  1, 1, 3, FALSE),
(7,  7,  0, 2, 2, TRUE),
(8,  8,  6, 4, 5, TRUE),
(9,  9,  0, 0, 2, FALSE),
(10, 10, 4, 6, 4, TRUE);

-- ---------------------------------------------------------------------
-- Atividade Pecuária (1:N com Estabelecimento - 15 registros)
-- ---------------------------------------------------------------------
INSERT INTO ATIVIDADE_PECUARIA
    (id_atividade_pecuaria, id_estabelecimento, tipo_rebanho, efetivo_total,
     finalidade_criacao, quantidade_vendida, valor_venda, producao_leite) VALUES
(1,  1,  'bovino', 320, 'corte',   80,  420000.00, NULL),
(2,  1,  'aves',   150, 'corte',   100, 3500.00,   NULL),
(3,  2,  'bovino', 45,  'leite',   10,  32000.00,  18000.00),
(4,  3,  'bovino', 600, 'corte',   200, 950000.00, NULL),
(5,  4,  'suíno',  800, 'corte',   500, 680000.00, NULL),
(6,  4,  'bovino', 1200,'corte',   350, 1750000.00,NULL),
(7,  5,  'ovino',  90,  'corte',   30,  21000.00,  NULL),
(8,  6,  'bovino', 60,  'leite',   5,   18000.00,  45000.00),
(9,  7,  'caprino',40,  'leite',   8,   9000.00,   6000.00),
(10, 8,  'bovino', 500, 'trabalho',0,   0.00,      NULL),
(11, 8,  'aves',   2000,'corte',   1500,55000.00,  NULL),
(12, 9,  'suíno',  25,  'corte',   15,  11000.00,  NULL),
(13, 10, 'bovino', 180, 'corte',   60,  280000.00, NULL),
(14, 10, 'ovino',  70,  'corte',   20,  14000.00,  NULL),
(15, 6,  'aves',   300, 'corte',   250, 7500.00,   NULL);

-- ---------------------------------------------------------------------
-- Atividade de Produção Vegetal (1:N com Estabelecimento - 12 registros)
-- ---------------------------------------------------------------------
INSERT INTO ATIVIDADE_PRODUCAO_VEGETAL
    (id_atividade_vegetal, id_estabelecimento, produto_cultivado, area_colhida,
     quantidade_produzida, quantidade_vendida, preco_medio_venda) VALUES
(1,  1,  'lavoura temporária', 60.00,  3600.00, 3400.00, 95.00),
(2,  2,  'horticultura',        5.00,   800.00,  750.00, 3.20),
(3,  3,  'lavoura temporária', 280.00, 16800.00,16500.00, 98.50),
(4,  4,  'lavoura permanente', 150.00, 4500.00, 4200.00, 420.00),
(5,  5,  'lavoura temporária', 120.00, 7200.00, 7000.00, 96.00),
(6,  6,  'horticultura',        3.50,   600.00,  600.00, 2.80),
(7,  7,  'lavoura temporária', 90.00,  5400.00, 5300.00, 94.00),
(8,  8,  'lavoura permanente', 200.00, 6000.00, 5800.00, 410.00),
(9,  9,  'floricultura',        1.20,   400.00,  400.00, 12.00),
(10, 10, 'lavoura temporária', 100.00, 6000.00, 5900.00, 97.00),
(11, 3,  'lavoura permanente',  40.00, 1200.00, 1100.00, 430.00),
(12, 8,  'horticultura',         4.00,  700.00,  680.00, 3.10);

-- ---------------------------------------------------------------------
-- Despesas (1:N com Estabelecimento - 15 registros)
-- ---------------------------------------------------------------------
INSERT INTO DESPESAS (id_despesa, id_estabelecimento, categoria, valor) VALUES
(1,  1,  'salários',    45000.00),
(2,  1,  'insumos',     22000.00),
(3,  2,  'energia',      3200.00),
(4,  3,  'máquinas',    85000.00),
(5,  3,  'transporte',  12000.00),
(6,  4,  'salários',   180000.00),
(7,  4,  'insumos',     95000.00),
(8,  5,  'energia',      5400.00),
(9,  6,  'outras',       2100.00),
(10, 7,  'transporte',   8700.00),
(11, 8,  'salários',    62000.00),
(12, 8,  'máquinas',    41000.00),
(13, 9,  'insumos',      9800.00),
(14, 10, 'energia',      4300.00),
(15, 10, 'salários',    38000.00);

-- ---------------------------------------------------------------------
-- Financiamentos (1:N com Estabelecimento - 11 registros)
-- ---------------------------------------------------------------------
INSERT INTO FINANCIAMENTOS (id_financiamento, id_estabelecimento, finalidade_financiamento, agente_financiador) VALUES
(1,  1,  'Investimento',   'banco'),
(2,  2,  'Custeio',        'cooperativa'),
(3,  3,  'Comercialização','banco'),
(4,  4,  'Manutenção',     'governo'),
(5,  4,  'Investimento',   'banco'),
(6,  5,  'Custeio',        'cooperativa'),
(7,  6,  'Investimento',   'outros'),
(8,  7,  'Custeio',        'banco'),
(9,  8,  'Manutenção',     'governo'),
(10, 9,  'Investimento',   'cooperativa'),
(11, 10, 'Custeio',        'banco');

-- =====================================================================
-- Fim do script
-- =====================================================================