-- TEAM PRIME - Merchant Onboarding database
-- Run this ONCE in MySQL Workbench (or the mysql command line).
-- This is the table script from Sql_rakit.docx, with the database name added.

CREATE DATABASE IF NOT EXISTS merchant_onboarding;
USE merchant_onboarding;

CREATE TABLE merchants (
    merchant_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    business_type VARCHAR(50),
    business_name VARCHAR(150),
    legal_name VARCHAR(150),
    business_category VARCHAR(100),
    registration_number VARCHAR(100),
    registration_date DATE,
    business_address TEXT,
    contact_number VARCHAR(20),
    email VARCHAR(150),
    number_of_directors INT,
    application_status VARCHAR(50) DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE documents (
    document_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    merchant_id BIGINT,
    document_type VARCHAR(100),
    file_name VARCHAR(255),
    file_path VARCHAR(500),
    upload_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    verification_status VARCHAR(50) DEFAULT 'PENDING',
    FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id)
);

CREATE TABLE application_history (
    history_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    merchant_id BIGINT,
    previous_status VARCHAR(50),
    new_status VARCHAR(50),
    officer_comment TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id)
);

CREATE TABLE ai_results (
    result_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    merchant_id BIGINT,
    extracted_name VARCHAR(150),
    extracted_registration_number VARCHAR(100),
    document_match BOOLEAN,
    risk_score DOUBLE,
    risk_level VARCHAR(30),
    explanation TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id)
);
