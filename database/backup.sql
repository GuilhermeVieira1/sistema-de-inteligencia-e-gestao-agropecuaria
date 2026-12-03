-- MySQL dump 10.13  Distrib 8.0.28, for Win64 (x86_64)
--
-- Host: localhost    Database: siga
-- ------------------------------------------------------
-- Server version	8.0.28

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `siga`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `siga` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `siga`;

--
-- Table structure for table `atividade_pecuaria`
--

DROP TABLE IF EXISTS `atividade_pecuaria`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `atividade_pecuaria` (
  `id_atividade_pecuaria` int NOT NULL AUTO_INCREMENT,
  `id_estabelecimento` int NOT NULL,
  `tipo_rebanho` enum('bovino','suíno','ovino','caprino','aves','outros') NOT NULL,
  `efetivo_total` int unsigned NOT NULL,
  `finalidade_criacao` enum('corte','leite','trabalho') NOT NULL,
  `quantidade_vendida` int unsigned NOT NULL DEFAULT '0',
  `valor_venda` decimal(12,2) NOT NULL DEFAULT '0.00',
  `producao_leite` decimal(10,2) DEFAULT NULL COMMENT 'Produção de leite em litros, quando aplicável',
  PRIMARY KEY (`id_atividade_pecuaria`),
  KEY `fk_atividade_pecuaria_estabelecimento` (`id_estabelecimento`),
  KEY `idx_atividade_pecuaria_tipo` (`tipo_rebanho`),
  CONSTRAINT `fk_atividade_pecuaria_estabelecimento` FOREIGN KEY (`id_estabelecimento`) REFERENCES `estabelecimento_agropecuario` (`id_estabelecimento`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `atividade_pecuaria`
--

LOCK TABLES `atividade_pecuaria` WRITE;
/*!40000 ALTER TABLE `atividade_pecuaria` DISABLE KEYS */;
INSERT INTO `atividade_pecuaria` VALUES (1,1,'bovino',320,'corte',80,420000.00,NULL),(2,1,'aves',150,'corte',100,3500.00,NULL),(3,2,'bovino',45,'leite',10,32000.00,18000.00),(4,3,'bovino',600,'corte',200,950000.00,NULL),(5,4,'suíno',800,'corte',500,680000.00,NULL),(6,4,'bovino',1200,'corte',350,1750000.00,NULL),(7,5,'ovino',90,'corte',30,21000.00,NULL),(8,6,'bovino',60,'leite',5,18000.00,45000.00),(9,7,'caprino',40,'leite',8,9000.00,6000.00),(10,8,'bovino',500,'trabalho',0,0.00,NULL),(11,8,'aves',2000,'corte',1500,55000.00,NULL),(12,9,'suíno',25,'corte',15,11000.00,NULL),(13,10,'bovino',180,'corte',60,280000.00,NULL),(14,10,'ovino',70,'corte',20,14000.00,NULL),(15,6,'aves',300,'corte',250,7500.00,NULL);
/*!40000 ALTER TABLE `atividade_pecuaria` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `atividade_producao_vegetal`
--

DROP TABLE IF EXISTS `atividade_producao_vegetal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `atividade_producao_vegetal` (
  `id_atividade_vegetal` int NOT NULL AUTO_INCREMENT,
  `id_estabelecimento` int NOT NULL,
  `produto_cultivado` enum('lavoura temporária','lavoura permanente','horticultura','floricultura','outros') NOT NULL,
  `area_colhida` decimal(10,2) NOT NULL,
  `quantidade_produzida` decimal(12,2) NOT NULL,
  `quantidade_vendida` decimal(12,2) NOT NULL DEFAULT '0.00',
  `preco_medio_venda` decimal(10,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`id_atividade_vegetal`),
  KEY `fk_atividade_vegetal_estabelecimento` (`id_estabelecimento`),
  KEY `idx_atividade_vegetal_produto` (`produto_cultivado`),
  CONSTRAINT `fk_atividade_vegetal_estabelecimento` FOREIGN KEY (`id_estabelecimento`) REFERENCES `estabelecimento_agropecuario` (`id_estabelecimento`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `atividade_producao_vegetal`
--

LOCK TABLES `atividade_producao_vegetal` WRITE;
/*!40000 ALTER TABLE `atividade_producao_vegetal` DISABLE KEYS */;
INSERT INTO `atividade_producao_vegetal` VALUES (1,1,'lavoura temporária',60.00,3600.00,3400.00,95.00),(2,2,'horticultura',5.00,800.00,750.00,3.20),(3,3,'lavoura temporária',280.00,16800.00,16500.00,98.50),(4,4,'lavoura permanente',150.00,4500.00,4200.00,420.00),(5,5,'lavoura temporária',120.00,7200.00,7000.00,96.00),(6,6,'horticultura',3.50,600.00,600.00,2.80),(7,7,'lavoura temporária',90.00,5400.00,5300.00,94.00),(8,8,'lavoura permanente',200.00,6000.00,5800.00,410.00),(9,9,'floricultura',1.20,400.00,400.00,12.00),(10,10,'lavoura temporária',100.00,6000.00,5900.00,97.00),(11,3,'lavoura permanente',40.00,1200.00,1100.00,430.00),(12,8,'horticultura',4.00,700.00,680.00,3.10);
/*!40000 ALTER TABLE `atividade_producao_vegetal` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `condicao_legal_produtor`
--

DROP TABLE IF EXISTS `condicao_legal_produtor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `condicao_legal_produtor` (
  `id_condicao_legal` int NOT NULL AUTO_INCREMENT,
  `descricao` enum('produtor individual','casal','cooperativa','governo','outra condição') NOT NULL,
  PRIMARY KEY (`id_condicao_legal`),
  UNIQUE KEY `descricao` (`descricao`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `condicao_legal_produtor`
--

LOCK TABLES `condicao_legal_produtor` WRITE;
/*!40000 ALTER TABLE `condicao_legal_produtor` DISABLE KEYS */;
INSERT INTO `condicao_legal_produtor` VALUES (1,'produtor individual'),(2,'casal'),(3,'cooperativa'),(4,'governo'),(5,'outra condição');
/*!40000 ALTER TABLE `condicao_legal_produtor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `despesas`
--

DROP TABLE IF EXISTS `despesas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `despesas` (
  `id_despesa` int NOT NULL AUTO_INCREMENT,
  `id_estabelecimento` int NOT NULL,
  `categoria` enum('salários','insumos','energia','transporte','máquinas','outras') NOT NULL,
  `valor` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id_despesa`),
  KEY `fk_despesas_estabelecimento` (`id_estabelecimento`),
  KEY `idx_despesas_categoria` (`categoria`),
  CONSTRAINT `fk_despesas_estabelecimento` FOREIGN KEY (`id_estabelecimento`) REFERENCES `estabelecimento_agropecuario` (`id_estabelecimento`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `despesas`
--

LOCK TABLES `despesas` WRITE;
/*!40000 ALTER TABLE `despesas` DISABLE KEYS */;
INSERT INTO `despesas` VALUES (1,1,'salários',45000.00),(2,1,'insumos',22000.00),(3,2,'energia',3200.00),(4,3,'máquinas',85000.00),(5,3,'transporte',12000.00),(6,4,'salários',180000.00),(7,4,'insumos',95000.00),(8,5,'energia',5400.00),(9,6,'outras',2100.00),(10,7,'transporte',8700.00),(11,8,'salários',62000.00),(12,8,'máquinas',41000.00),(13,9,'insumos',9800.00),(14,10,'energia',4300.00),(15,10,'salários',38000.00);
/*!40000 ALTER TABLE `despesas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `estabelecimento_agropecuario`
--

DROP TABLE IF EXISTS `estabelecimento_agropecuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `estabelecimento_agropecuario` (
  `id_estabelecimento` int NOT NULL AUTO_INCREMENT,
  `id_municipio` int NOT NULL,
  `id_condicao_legal` int NOT NULL,
  `nome` varchar(150) NOT NULL,
  `area_total` decimal(10,2) NOT NULL,
  `unidade_medida_area` varchar(20) NOT NULL DEFAULT 'hectares',
  `possui_acesso_internet` tinyint(1) NOT NULL DEFAULT '0',
  `possui_energia_eletrica` tinyint(1) NOT NULL DEFAULT '0',
  `possui_dap` tinyint(1) NOT NULL DEFAULT '0',
  `observacoes` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_estabelecimento`),
  KEY `fk_estabelecimento_municipio` (`id_municipio`),
  KEY `fk_estabelecimento_condicao_legal` (`id_condicao_legal`),
  KEY `idx_estabelecimento_nome` (`nome`),
  KEY `idx_estabelecimento_area` (`area_total`),
  CONSTRAINT `fk_estabelecimento_condicao_legal` FOREIGN KEY (`id_condicao_legal`) REFERENCES `condicao_legal_produtor` (`id_condicao_legal`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_estabelecimento_municipio` FOREIGN KEY (`id_municipio`) REFERENCES `municipio` (`id_municipio`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `estabelecimento_agropecuario`
--

LOCK TABLES `estabelecimento_agropecuario` WRITE;
/*!40000 ALTER TABLE `estabelecimento_agropecuario` DISABLE KEYS */;
INSERT INTO `estabelecimento_agropecuario` VALUES (1,1,1,'Fazenda Boa Esperança',120.50,'hectares',1,1,1,'Produção mista'),(2,2,2,'Sítio Dois Irmãos',45.00,'hectares',1,1,0,NULL),(3,3,1,'Fazenda Santa Luzia',320.75,'hectares',0,1,1,'Foco em soja'),(4,4,3,'Cooperativa Agropecuária Sul',850.00,'hectares',1,1,1,'Cooperativa regional'),(5,5,1,'Fazenda Três Marias',210.30,'hectares',1,1,0,NULL),(6,6,2,'Sítio Fronteira Verde',68.40,'hectares',0,1,1,'Pecuária leiteira'),(7,7,5,'Estabelecimento Rio Doce',150.00,'hectares',1,0,0,NULL),(8,8,1,'Fazenda Amambaí Rico',410.00,'hectares',1,1,1,NULL),(9,9,2,'Sítio Caarapó Novo',32.80,'hectares',0,1,0,'Pequena propriedade'),(10,10,4,'Assentamento Dois Irmãos',180.90,'hectares',1,1,1,'Assentamento rural');
/*!40000 ALTER TABLE `estabelecimento_agropecuario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `financiamentos`
--

DROP TABLE IF EXISTS `financiamentos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `financiamentos` (
  `id_financiamento` int NOT NULL AUTO_INCREMENT,
  `id_estabelecimento` int NOT NULL,
  `finalidade_financiamento` varchar(100) NOT NULL,
  `agente_financiador` enum('banco','cooperativa','governo','outros') NOT NULL,
  PRIMARY KEY (`id_financiamento`),
  KEY `fk_financiamentos_estabelecimento` (`id_estabelecimento`),
  KEY `idx_financiamentos_agente` (`agente_financiador`),
  CONSTRAINT `fk_financiamentos_estabelecimento` FOREIGN KEY (`id_estabelecimento`) REFERENCES `estabelecimento_agropecuario` (`id_estabelecimento`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `financiamentos`
--

LOCK TABLES `financiamentos` WRITE;
/*!40000 ALTER TABLE `financiamentos` DISABLE KEYS */;
INSERT INTO `financiamentos` VALUES (1,1,'Investimento','banco'),(2,2,'Custeio','cooperativa'),(3,3,'Comercialização','banco'),(4,4,'Manutenção','governo'),(5,4,'Investimento','banco'),(6,5,'Custeio','cooperativa'),(7,6,'Investimento','outros'),(8,7,'Custeio','banco'),(9,8,'Manutenção','governo'),(10,9,'Investimento','cooperativa'),(11,10,'Custeio','banco');
/*!40000 ALTER TABLE `financiamentos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mao_de_obra`
--

DROP TABLE IF EXISTS `mao_de_obra`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mao_de_obra` (
  `id_mao_obra` int NOT NULL AUTO_INCREMENT,
  `id_estabelecimento` int NOT NULL,
  `quantidade_trabalhadores_permanentes` smallint unsigned NOT NULL DEFAULT '0',
  `quantidade_trabalhadores_temporarios` smallint unsigned NOT NULL DEFAULT '0',
  `quantidade_familiares` smallint unsigned NOT NULL DEFAULT '0',
  `indicador_contratacao_servicos` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id_mao_obra`),
  UNIQUE KEY `id_estabelecimento` (`id_estabelecimento`),
  CONSTRAINT `fk_mao_obra_estabelecimento` FOREIGN KEY (`id_estabelecimento`) REFERENCES `estabelecimento_agropecuario` (`id_estabelecimento`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mao_de_obra`
--

LOCK TABLES `mao_de_obra` WRITE;
/*!40000 ALTER TABLE `mao_de_obra` DISABLE KEYS */;
INSERT INTO `mao_de_obra` VALUES (1,1,3,2,4,1),(2,2,1,0,2,0),(3,3,5,8,3,1),(4,4,12,15,6,1),(5,5,2,3,2,0),(6,6,1,1,3,0),(7,7,0,2,2,1),(8,8,6,4,5,1),(9,9,0,0,2,0),(10,10,4,6,4,1);
/*!40000 ALTER TABLE `mao_de_obra` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `municipio`
--

DROP TABLE IF EXISTS `municipio`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `municipio` (
  `id_municipio` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `uf` char(2) NOT NULL,
  PRIMARY KEY (`id_municipio`),
  KEY `idx_municipio_nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `municipio`
--

LOCK TABLES `municipio` WRITE;
/*!40000 ALTER TABLE `municipio` DISABLE KEYS */;
INSERT INTO `municipio` VALUES (1,'Dourados','MS'),(2,'Campo Grande','MS'),(3,'Maracaju','MS'),(4,'Itaporã','MS'),(5,'Rio Brilhante','MS'),(6,'Ponta Porã','MS'),(7,'Naviraí','MS'),(8,'Amambai','MS'),(9,'Caarapó','MS'),(10,'Dois Irmãos do Buriti','MS');
/*!40000 ALTER TABLE `municipio` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `produtor`
--

DROP TABLE IF EXISTS `produtor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `produtor` (
  `id_produtor` int NOT NULL AUTO_INCREMENT,
  `id_estabelecimento` int NOT NULL,
  `sexo` enum('masculino','feminino') NOT NULL,
  `idade` tinyint unsigned NOT NULL,
  `cor_raca` enum('branca','preta','amarela','parda','indígena') NOT NULL,
  `escolaridade` varchar(80) NOT NULL,
  PRIMARY KEY (`id_produtor`),
  UNIQUE KEY `id_estabelecimento` (`id_estabelecimento`),
  CONSTRAINT `fk_produtor_estabelecimento` FOREIGN KEY (`id_estabelecimento`) REFERENCES `estabelecimento_agropecuario` (`id_estabelecimento`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `produtor`
--

LOCK TABLES `produtor` WRITE;
/*!40000 ALTER TABLE `produtor` DISABLE KEYS */;
INSERT INTO `produtor` VALUES (1,1,'masculino',52,'parda','Regular do ensino médio ou 2º grau'),(2,2,'feminino',47,'branca','Superior de graduação'),(3,3,'masculino',61,'branca','Antigo primário (elementar)'),(4,4,'masculino',39,'preta','Técnico de ensino médio ou do 2º grau'),(5,5,'feminino',55,'parda','Regular do ensino fundamental ou 1º grau'),(6,6,'masculino',44,'indígena','Educação de jovens e adultos (EJA)'),(7,7,'feminino',33,'branca','Superior de graduação'),(8,8,'masculino',58,'parda','Antigo ginasial (médio 1º ciclo)'),(9,9,'feminino',29,'amarela','Regular do ensino médio ou 2º grau'),(10,10,'masculino',66,'preta','Nunca frequentou escola');
/*!40000 ALTER TABLE `produtor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'siga'
--

--
-- Dumping routines for database 'siga'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-10-04 22:22:03
