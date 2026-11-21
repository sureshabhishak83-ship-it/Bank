CREATE DATABASE  IF NOT EXISTS `team_prime_onboarding` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `team_prime_onboarding`;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: team_prime_onboarding
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `ai_processing_runs`
--

DROP TABLE IF EXISTS `ai_processing_runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_processing_runs` (
  `ai_run_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `document_id` bigint unsigned NOT NULL,
  `processor_name` varchar(100) NOT NULL,
  `processor_version` varchar(50) DEFAULT NULL,
  `run_status` enum('QUEUED','RUNNING','SUCCEEDED','FAILED') NOT NULL DEFAULT 'QUEUED',
  `overall_confidence` decimal(5,4) DEFAULT NULL,
  `failure_code` varchar(100) DEFAULT NULL,
  `started_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `finished_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`ai_run_id`),
  KEY `idx_ai_runs_doc_status` (`document_id`,`run_status`),
  CONSTRAINT `fk_ai_runs_doc` FOREIGN KEY (`document_id`) REFERENCES `documents` (`document_id`) ON DELETE RESTRICT,
  CONSTRAINT `ck_ai_confidence` CHECK (((`overall_confidence` is null) or (`overall_confidence` between 0 and 1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_processing_runs`
--

LOCK TABLES `ai_processing_runs` WRITE;
/*!40000 ALTER TABLE `ai_processing_runs` DISABLE KEYS */;
/*!40000 ALTER TABLE `ai_processing_runs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `application_history`
--

DROP TABLE IF EXISTS `application_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `application_history` (
  `history_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint unsigned NOT NULL,
  `changed_by_user_id` bigint unsigned NOT NULL,
  `previous_status` enum('DRAFT','SUBMITTED','UNDER_REVIEW','NEEDS_MORE_INFO','APPROVED','REJECTED','WITHDRAWN') DEFAULT NULL,
  `new_status` enum('DRAFT','SUBMITTED','UNDER_REVIEW','NEEDS_MORE_INFO','APPROVED','REJECTED','WITHDRAWN') NOT NULL,
  `officer_comment` text,
  `changed_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`history_id`),
  KEY `idx_history_app_time` (`application_id`,`changed_at`),
  KEY `idx_history_actor` (`changed_by_user_id`),
  CONSTRAINT `fk_history_actor` FOREIGN KEY (`changed_by_user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_history_app` FOREIGN KEY (`application_id`) REFERENCES `applications` (`application_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `application_history`
--

LOCK TABLES `application_history` WRITE;
/*!40000 ALTER TABLE `application_history` DISABLE KEYS */;
/*!40000 ALTER TABLE `application_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `applications`
--

DROP TABLE IF EXISTS `applications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `applications` (
  `application_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `reference_code` char(16) NOT NULL,
  `merchant_id` bigint unsigned NOT NULL,
  `submitted_by_user_id` bigint unsigned NOT NULL,
  `facility_type` enum('POS','QR','IPG') NOT NULL,
  `application_status` enum('DRAFT','SUBMITTED','UNDER_REVIEW','NEEDS_MORE_INFO','APPROVED','REJECTED','WITHDRAWN') NOT NULL DEFAULT 'DRAFT',
  `assigned_officer_id` bigint unsigned DEFAULT NULL,
  `submitted_at` datetime(6) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`application_id`),
  UNIQUE KEY `uq_applications_reference` (`reference_code`),
  KEY `idx_applications_merchant` (`merchant_id`),
  KEY `idx_applications_submitter` (`submitted_by_user_id`),
  KEY `idx_applications_officer` (`assigned_officer_id`),
  KEY `idx_applications_status_created` (`application_status`,`created_at`),
  CONSTRAINT `fk_apps_merchant` FOREIGN KEY (`merchant_id`) REFERENCES `merchants` (`merchant_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_apps_officer` FOREIGN KEY (`assigned_officer_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_apps_submitter` FOREIGN KEY (`submitted_by_user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `applications`
--

LOCK TABLES `applications` WRITE;
/*!40000 ALTER TABLE `applications` DISABLE KEYS */;
/*!40000 ALTER TABLE `applications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_logs` (
  `audit_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `actor_user_id` bigint unsigned DEFAULT NULL,
  `application_id` bigint unsigned DEFAULT NULL,
  `event_type` varchar(100) NOT NULL,
  `entity_type` varchar(80) NOT NULL,
  `entity_id` bigint unsigned DEFAULT NULL,
  `request_id` char(36) DEFAULT NULL,
  `details_json` json DEFAULT NULL,
  `occurred_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`audit_id`),
  KEY `idx_audit_app_time` (`application_id`,`occurred_at`),
  KEY `idx_audit_actor_time` (`actor_user_id`,`occurred_at`),
  KEY `idx_audit_event_time` (`event_type`,`occurred_at`),
  CONSTRAINT `fk_audit_actor` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_audit_app` FOREIGN KEY (`application_id`) REFERENCES `applications` (`application_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_logs`
--

LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `audit_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bank_accounts`
--

DROP TABLE IF EXISTS `bank_accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bank_accounts` (
  `bank_account_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint unsigned NOT NULL,
  `bank_name` varchar(150) NOT NULL,
  `bank_code` varchar(20) NOT NULL,
  `branch_code` varchar(20) NOT NULL,
  `branch_name` varchar(150) DEFAULT NULL,
  `account_holder_name` varchar(150) NOT NULL,
  `account_number_ciphertext` varbinary(512) NOT NULL,
  `account_number_hmac` binary(32) NOT NULL,
  `account_number_last4` char(4) NOT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`bank_account_id`),
  UNIQUE KEY `uq_bank_accounts_application` (`application_id`),
  KEY `idx_accounts_hmac` (`account_number_hmac`),
  CONSTRAINT `fk_bank_accounts_app` FOREIGN KEY (`application_id`) REFERENCES `applications` (`application_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bank_accounts`
--

LOCK TABLES `bank_accounts` WRITE;
/*!40000 ALTER TABLE `bank_accounts` DISABLE KEYS */;
/*!40000 ALTER TABLE `bank_accounts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `consent_records`
--

DROP TABLE IF EXISTS `consent_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `consent_records` (
  `consent_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `consent_version` varchar(50) NOT NULL,
  `acceptance_source` enum('WEB','OFFICER_ASSISTED') NOT NULL DEFAULT 'WEB',
  `accepted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`consent_id`),
  UNIQUE KEY `uq_consent_app_user_version` (`application_id`,`user_id`,`consent_version`),
  KEY `idx_consent_user` (`user_id`),
  CONSTRAINT `fk_consent_app` FOREIGN KEY (`application_id`) REFERENCES `applications` (`application_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_consent_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `consent_records`
--

LOCK TABLES `consent_records` WRITE;
/*!40000 ALTER TABLE `consent_records` DISABLE KEYS */;
/*!40000 ALTER TABLE `consent_records` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `documents`
--

DROP TABLE IF EXISTS `documents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `documents` (
  `document_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint unsigned NOT NULL,
  `person_id` bigint unsigned DEFAULT NULL,
  `uploaded_by_user_id` bigint unsigned NOT NULL,
  `document_type` enum('NIC','BUSINESS_REGISTRATION','MERCHANT_SIGNATURE','BANK_STATEMENT','INCORPORATION','FORM_1_OR_15','ARTICLES_OF_ASSOCIATION','BOARD_RESOLUTION','ADDRESS_PROOF','OTHER') NOT NULL,
  `original_filename` varchar(255) NOT NULL,
  `storage_object_key` varchar(512) NOT NULL,
  `mime_type` enum('application/pdf','image/jpeg','image/png') NOT NULL,
  `file_size_bytes` bigint unsigned NOT NULL,
  `sha256_digest` binary(32) NOT NULL,
  `malware_scan_status` enum('PENDING','CLEAN','BLOCKED') NOT NULL DEFAULT 'PENDING',
  `uploaded_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`document_id`),
  UNIQUE KEY `uq_documents_storage_key` (`storage_object_key`),
  KEY `idx_docs_app_type` (`application_id`,`document_type`),
  KEY `idx_docs_person` (`person_id`),
  KEY `idx_docs_uploader` (`uploaded_by_user_id`),
  CONSTRAINT `fk_docs_app` FOREIGN KEY (`application_id`) REFERENCES `applications` (`application_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_docs_person` FOREIGN KEY (`person_id`) REFERENCES `merchant_people` (`person_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_docs_uploader` FOREIGN KEY (`uploaded_by_user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `ck_docs_file_size` CHECK ((`file_size_bytes` between 1 and 10485760))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `documents`
--

LOCK TABLES `documents` WRITE;
/*!40000 ALTER TABLE `documents` DISABLE KEYS */;
/*!40000 ALTER TABLE `documents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `extracted_fields`
--

DROP TABLE IF EXISTS `extracted_fields`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `extracted_fields` (
  `extracted_field_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ai_run_id` bigint unsigned NOT NULL,
  `field_key` varchar(100) NOT NULL,
  `occurrence_index` smallint unsigned NOT NULL DEFAULT '0',
  `value_ciphertext` varbinary(2048) NOT NULL,
  `value_hmac` binary(32) DEFAULT NULL,
  `confidence` decimal(5,4) DEFAULT NULL,
  `source_page` smallint unsigned DEFAULT NULL,
  `extracted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`extracted_field_id`),
  UNIQUE KEY `uq_fields_run_key_occ` (`ai_run_id`,`field_key`,`occurrence_index`),
  CONSTRAINT `fk_fields_run` FOREIGN KEY (`ai_run_id`) REFERENCES `ai_processing_runs` (`ai_run_id`) ON DELETE RESTRICT,
  CONSTRAINT `ck_fields_confidence` CHECK (((`confidence` is null) or (`confidence` between 0 and 1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `extracted_fields`
--

LOCK TABLES `extracted_fields` WRITE;
/*!40000 ALTER TABLE `extracted_fields` DISABLE KEYS */;
/*!40000 ALTER TABLE `extracted_fields` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `merchant_people`
--

DROP TABLE IF EXISTS `merchant_people`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `merchant_people` (
  `person_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `merchant_id` bigint unsigned NOT NULL,
  `person_role` enum('OWNER','DIRECTOR','AUTHORIZED_SIGNATORY') NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `nic_ciphertext` varbinary(512) DEFAULT NULL,
  `nic_hmac` binary(32) DEFAULT NULL,
  `nic_last4` char(4) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `address` text,
  `contact_number` varchar(25) DEFAULT NULL,
  `email` varchar(254) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`person_id`),
  KEY `idx_people_merchant_role` (`merchant_id`,`person_role`),
  KEY `idx_people_nic_hmac` (`nic_hmac`),
  CONSTRAINT `fk_people_merchant` FOREIGN KEY (`merchant_id`) REFERENCES `merchants` (`merchant_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `merchant_people`
--

LOCK TABLES `merchant_people` WRITE;
/*!40000 ALTER TABLE `merchant_people` DISABLE KEYS */;
/*!40000 ALTER TABLE `merchant_people` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `merchants`
--

DROP TABLE IF EXISTS `merchants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `merchants` (
  `merchant_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `created_by_user_id` bigint unsigned NOT NULL,
  `business_type` enum('INDIVIDUAL','SOLE_PROPRIETOR','PRIVATE_LIMITED') NOT NULL,
  `legal_name` varchar(150) NOT NULL,
  `business_name` varchar(150) NOT NULL,
  `business_category` varchar(100) NOT NULL,
  `other_category` varchar(100) DEFAULT NULL,
  `registration_number` varchar(100) DEFAULT NULL,
  `registration_date` date DEFAULT NULL,
  `registered_address` text NOT NULL,
  `contact_number` varchar(25) NOT NULL,
  `contact_email` varchar(254) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`merchant_id`),
  KEY `idx_merchants_creator` (`created_by_user_id`),
  KEY `idx_merchants_reg_no` (`registration_number`),
  CONSTRAINT `fk_merchants_creator` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT,
  CONSTRAINT `ck_merchants_category` CHECK ((((`business_category` = _utf8mb4'Other') and (`other_category` is not null)) or ((`business_category` <> _utf8mb4'Other') and (`other_category` is null))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `merchants`
--

LOCK TABLES `merchants` WRITE;
/*!40000 ALTER TABLE `merchants` DISABLE KEYS */;
/*!40000 ALTER TABLE `merchants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `risk_assessments`
--

DROP TABLE IF EXISTS `risk_assessments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `risk_assessments` (
  `risk_assessment_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint unsigned NOT NULL,
  `risk_score` decimal(5,2) NOT NULL,
  `risk_level` enum('LOW','MEDIUM','HIGH') NOT NULL,
  `model_version` varchar(50) NOT NULL,
  `produced_by` enum('RULE_ENGINE','AI_SERVICE') NOT NULL,
  `summary_explanation` text NOT NULL,
  `assessed_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`risk_assessment_id`),
  KEY `idx_risk_app_time` (`application_id`,`assessed_at`),
  CONSTRAINT `fk_risk_app` FOREIGN KEY (`application_id`) REFERENCES `applications` (`application_id`) ON DELETE RESTRICT,
  CONSTRAINT `ck_risk_score` CHECK ((`risk_score` between 0 and 100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `risk_assessments`
--

LOCK TABLES `risk_assessments` WRITE;
/*!40000 ALTER TABLE `risk_assessments` DISABLE KEYS */;
/*!40000 ALTER TABLE `risk_assessments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `risk_factors`
--

DROP TABLE IF EXISTS `risk_factors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `risk_factors` (
  `risk_factor_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `risk_assessment_id` bigint unsigned NOT NULL,
  `verification_check_id` bigint unsigned DEFAULT NULL,
  `factor_code` varchar(100) NOT NULL,
  `score_contribution` decimal(6,2) NOT NULL DEFAULT '0.00',
  `explanation` varchar(1000) NOT NULL,
  PRIMARY KEY (`risk_factor_id`),
  KEY `idx_factors_assessment` (`risk_assessment_id`),
  KEY `idx_factors_check` (`verification_check_id`),
  CONSTRAINT `fk_factors_assessment` FOREIGN KEY (`risk_assessment_id`) REFERENCES `risk_assessments` (`risk_assessment_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_factors_check` FOREIGN KEY (`verification_check_id`) REFERENCES `verification_checks` (`verification_check_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `risk_factors`
--

LOCK TABLES `risk_factors` WRITE;
/*!40000 ALTER TABLE `risk_factors` DISABLE KEYS */;
/*!40000 ALTER TABLE `risk_factors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `user_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `full_name` varchar(150) NOT NULL,
  `email` varchar(254) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `user_role` enum('MERCHANT','OFFICER','ADMIN') NOT NULL DEFAULT 'MERCHANT',
  `account_status` enum('ACTIVE','LOCKED','DISABLED') NOT NULL DEFAULT 'ACTIVE',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `verification_checks`
--

DROP TABLE IF EXISTS `verification_checks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `verification_checks` (
  `verification_check_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint unsigned NOT NULL,
  `document_id` bigint unsigned DEFAULT NULL,
  `ai_run_id` bigint unsigned DEFAULT NULL,
  `check_type` enum('FIELD_MATCH','MISSING_FIELD','DOCUMENT_PRESENT','ACCOUNT_NAME_MATCH','DOCUMENT_READABILITY','OTHER') NOT NULL,
  `check_key` varchar(100) NOT NULL,
  `result` enum('PASS','FAIL','REVIEW') NOT NULL,
  `checked_by` enum('RULE_ENGINE','AI_SERVICE','OFFICER') NOT NULL,
  `explanation` varchar(1000) NOT NULL,
  `checked_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`verification_check_id`),
  KEY `idx_checks_app_result` (`application_id`,`result`),
  KEY `idx_checks_doc` (`document_id`),
  KEY `idx_checks_ai_run` (`ai_run_id`),
  CONSTRAINT `fk_checks_ai_run` FOREIGN KEY (`ai_run_id`) REFERENCES `ai_processing_runs` (`ai_run_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_checks_app` FOREIGN KEY (`application_id`) REFERENCES `applications` (`application_id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_checks_doc` FOREIGN KEY (`document_id`) REFERENCES `documents` (`document_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `verification_checks`
--

LOCK TABLES `verification_checks` WRITE;
/*!40000 ALTER TABLE `verification_checks` DISABLE KEYS */;
/*!40000 ALTER TABLE `verification_checks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'team_prime_onboarding'
--

--
-- Dumping routines for database 'team_prime_onboarding'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-15 15:11:45
