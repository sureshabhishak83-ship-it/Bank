

CREATE DATABASE IF NOT EXISTS team_prime_onboarding
CHARACTER SET utf8mb4
COLLATE utf8mb4_0900_ai_ci;

USE team_prime_onboarding;

-- ============================================================
-- 1. REMOVE EXISTING TABLES
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS password_reset_tokens;
DROP TABLE IF EXISTS risk_factors;
DROP TABLE IF EXISTS risk_assessments;
DROP TABLE IF EXISTS verification_checks;
DROP TABLE IF EXISTS extracted_fields;
DROP TABLE IF EXISTS ai_processing_runs;
DROP TABLE IF EXISTS documents;
DROP TABLE IF EXISTS bank_accounts;
DROP TABLE IF EXISTS consent_records;
DROP TABLE IF EXISTS application_history;
DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS applications;
DROP TABLE IF EXISTS merchant_people;
DROP TABLE IF EXISTS merchants;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;


-- ============================================================
-- 2. USERS TABLE
-- ============================================================

CREATE TABLE users (
    user_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    full_name VARCHAR(150) NOT NULL,

    email VARCHAR(254) NOT NULL,

    password_hash VARCHAR(255) NOT NULL,

    user_role ENUM(
        'MERCHANT',
        'OFFICER',
        'ADMIN'
    ) NOT NULL DEFAULT 'MERCHANT',

    account_status ENUM(
        'ACTIVE',
        'LOCKED',
        'DISABLED'
    ) NOT NULL DEFAULT 'ACTIVE',

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) NOT NULL
    DEFAULT CURRENT_TIMESTAMP(6)
    ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (user_id),

    UNIQUE KEY uq_users_email (email)

) ENGINE=InnoDB;


-- ============================================================
-- 3. MERCHANTS TABLE
-- ============================================================

CREATE TABLE merchants (
    merchant_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    created_by_user_id BIGINT UNSIGNED NOT NULL,

    business_type ENUM(
        'INDIVIDUAL',
        'SOLE_PROPRIETOR',
        'PRIVATE_LIMITED'
    ) NOT NULL,

    legal_name VARCHAR(150) NOT NULL,

    business_name VARCHAR(150) NOT NULL,

    business_category VARCHAR(100) NOT NULL,

    other_category VARCHAR(100) DEFAULT NULL,

    registration_number VARCHAR(100) DEFAULT NULL,

    registration_date DATE DEFAULT NULL,

    registered_address TEXT NOT NULL,

    business_district VARCHAR(100) DEFAULT NULL,

    contact_number VARCHAR(25) NOT NULL,

    contact_email VARCHAR(254) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) NOT NULL
    DEFAULT CURRENT_TIMESTAMP(6)
    ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (merchant_id),

    KEY idx_merchants_creator (created_by_user_id),

    KEY idx_merchants_reg_no (registration_number),

    CONSTRAINT fk_merchants_creator
    FOREIGN KEY (created_by_user_id)
    REFERENCES users(user_id),

    CONSTRAINT ck_merchants_category
    CHECK (
        (business_category = 'Other' AND other_category IS NOT NULL)
        OR
        (business_category <> 'Other' AND other_category IS NULL)
    ),

    CONSTRAINT ck_merchants_registration
    CHECK (
        business_type = 'INDIVIDUAL'
        OR
        (registration_number IS NOT NULL AND registration_date IS NOT NULL)
    )

) ENGINE=InnoDB;


-- ============================================================
-- 4. MERCHANT PEOPLE TABLE
-- ============================================================

CREATE TABLE merchant_people (
    person_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    merchant_id BIGINT UNSIGNED NOT NULL,

    person_role ENUM(
        'OWNER',
        'DIRECTOR',
        'AUTHORIZED_SIGNATORY'
    ) NOT NULL,

    full_name VARCHAR(150) NOT NULL,

    nic_ciphertext VARBINARY(512) DEFAULT NULL,

    nic_hmac BINARY(32) DEFAULT NULL,

    nic_last4 CHAR(4) DEFAULT NULL,

    date_of_birth DATE DEFAULT NULL,

    address TEXT,

    contact_number VARCHAR(25),

    email VARCHAR(254),

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (person_id),

    KEY idx_people_merchant_role (merchant_id, person_role),

    KEY idx_people_nic_hmac (nic_hmac),

    CONSTRAINT fk_people_merchant
    FOREIGN KEY (merchant_id)
    REFERENCES merchants(merchant_id)

) ENGINE=InnoDB;


-- ============================================================
-- 5. APPLICATIONS TABLE
-- Merchant application and ticket information
-- ============================================================

CREATE TABLE applications (
    application_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    reference_code CHAR(16) NOT NULL,

    merchant_id BIGINT UNSIGNED NOT NULL,

    submitted_by_user_id BIGINT UNSIGNED NOT NULL,

    facility_type ENUM(
        'POS',
        'QR',
        'IPG'
    ) NOT NULL,

    application_status ENUM(
        'DRAFT',
        'SUBMITTED',
        'UNDER_REVIEW',
        'NEEDS_MORE_INFO',
        'APPROVED',
        'REJECTED',
        'WITHDRAWN'
    ) NOT NULL DEFAULT 'DRAFT',

    ai_decision ENUM(
        'PENDING',
        'LOW_RISK',
        'MEDIUM_RISK',
        'HIGH_RISK'
    ) NOT NULL DEFAULT 'PENDING',

    officer_review_required BOOLEAN NOT NULL DEFAULT TRUE,

    ai_decision_reason TEXT DEFAULT NULL,

    ai_decision_at DATETIME(6) DEFAULT NULL,

    assigned_officer_id BIGINT UNSIGNED DEFAULT NULL,

    submitted_at DATETIME(6) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) NOT NULL
    DEFAULT CURRENT_TIMESTAMP(6)
    ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (application_id),

    UNIQUE KEY uq_applications_reference (reference_code),

    KEY idx_applications_merchant (merchant_id),

    KEY idx_applications_submitter (submitted_by_user_id),

    KEY idx_applications_officer (assigned_officer_id),

    KEY idx_applications_status_created (
        application_status,
        created_at
    ),

    CONSTRAINT fk_apps_merchant
    FOREIGN KEY (merchant_id)
    REFERENCES merchants(merchant_id),

    CONSTRAINT fk_apps_submitter
    FOREIGN KEY (submitted_by_user_id)
    REFERENCES users(user_id),

    CONSTRAINT fk_apps_officer
    FOREIGN KEY (assigned_officer_id)
    REFERENCES users(user_id)

) ENGINE=InnoDB;


-- ============================================================
-- 6. BANK ACCOUNTS TABLE
-- ============================================================

CREATE TABLE bank_accounts (
    bank_account_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    application_id BIGINT UNSIGNED NOT NULL,

    bank_name VARCHAR(150) NOT NULL,

    bank_code VARCHAR(20) NOT NULL,

    branch_code VARCHAR(20) NOT NULL,

    branch_name VARCHAR(150) DEFAULT NULL,

    account_holder_name VARCHAR(150) NOT NULL,

    account_number_ciphertext VARBINARY(512) NOT NULL,

    account_number_hmac BINARY(32) NOT NULL,

    account_number_last4 CHAR(4) NOT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (bank_account_id),

    UNIQUE KEY uq_bank_accounts_application (application_id),

    KEY idx_accounts_hmac (account_number_hmac),

    CONSTRAINT fk_bank_accounts_app
    FOREIGN KEY (application_id)
    REFERENCES applications(application_id)

) ENGINE=InnoDB;


-- ============================================================
-- 7. DOCUMENTS TABLE
-- Uploaded merchant documents
-- ============================================================

CREATE TABLE documents (
    document_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    application_id BIGINT UNSIGNED NOT NULL,

    person_id BIGINT UNSIGNED DEFAULT NULL,

    uploaded_by_user_id BIGINT UNSIGNED NOT NULL,

    document_type ENUM(
        'NIC',
        'BUSINESS_REGISTRATION',
        'MERCHANT_SIGNATURE',
        'BANK_STATEMENT',
        'BANK_ACCOUNT_PROOF',
        'INCORPORATION',
        'FORM_1_OR_15',
        'ARTICLES_OF_ASSOCIATION',
        'BOARD_RESOLUTION',
        'OTHER'
    ) NOT NULL,

    original_filename VARCHAR(255) NOT NULL,

    storage_object_key VARCHAR(512) NOT NULL,

    mime_type ENUM(
        'application/pdf',
        'image/jpeg',
        'image/png'
    ) NOT NULL,

    file_size_bytes BIGINT UNSIGNED NOT NULL,

    sha256_digest BINARY(32) NOT NULL,

    malware_scan_status ENUM(
        'PENDING',
        'CLEAN',
        'BLOCKED'
    ) NOT NULL DEFAULT 'PENDING',

    uploaded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    deleted_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (document_id),

    UNIQUE KEY uq_documents_storage_key (storage_object_key),

    KEY idx_docs_app_type (application_id, document_type),

    KEY idx_docs_person (person_id),

    KEY idx_docs_uploader (uploaded_by_user_id),

    CONSTRAINT fk_docs_app
    FOREIGN KEY (application_id)
    REFERENCES applications(application_id),

    CONSTRAINT fk_docs_person
    FOREIGN KEY (person_id)
    REFERENCES merchant_people(person_id),

    CONSTRAINT fk_docs_uploader
    FOREIGN KEY (uploaded_by_user_id)
    REFERENCES users(user_id),

    CONSTRAINT ck_docs_file_size
    CHECK (file_size_bytes BETWEEN 1 AND 10485760)

) ENGINE=InnoDB;


-- ============================================================
-- 8. AI PROCESSING RUNS TABLE
-- ============================================================

CREATE TABLE ai_processing_runs (
    ai_run_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    document_id BIGINT UNSIGNED NOT NULL,

    processor_name VARCHAR(100) NOT NULL,

    processor_version VARCHAR(50) DEFAULT NULL,

    run_status ENUM(
        'QUEUED',
        'RUNNING',
        'SUCCEEDED',
        'FAILED'
    ) NOT NULL DEFAULT 'QUEUED',

    overall_confidence DECIMAL(5,4) DEFAULT NULL,

    failure_code VARCHAR(100) DEFAULT NULL,

    started_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    finished_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (ai_run_id),

    KEY idx_ai_runs_doc_status (document_id, run_status),

    CONSTRAINT fk_ai_runs_doc
    FOREIGN KEY (document_id)
    REFERENCES documents(document_id),

    CONSTRAINT ck_ai_confidence
    CHECK (
        overall_confidence IS NULL
        OR overall_confidence BETWEEN 0 AND 1
    )

) ENGINE=InnoDB;


-- ============================================================
-- 9. EXTRACTED FIELDS TABLE
-- ============================================================

CREATE TABLE extracted_fields (
    extracted_field_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    ai_run_id BIGINT UNSIGNED NOT NULL,

    field_key VARCHAR(100) NOT NULL,

    occurrence_index SMALLINT UNSIGNED NOT NULL DEFAULT 0,

    value_ciphertext VARBINARY(2048) NOT NULL,

    value_hmac BINARY(32) DEFAULT NULL,

    confidence DECIMAL(5,4) DEFAULT NULL,

    source_page SMALLINT UNSIGNED DEFAULT NULL,

    extracted_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (extracted_field_id),

    UNIQUE KEY uq_fields_run_key_occ (
        ai_run_id,
        field_key,
        occurrence_index
    ),

    CONSTRAINT fk_fields_run
    FOREIGN KEY (ai_run_id)
    REFERENCES ai_processing_runs(ai_run_id),

    CONSTRAINT ck_fields_confidence
    CHECK (
        confidence IS NULL
        OR confidence BETWEEN 0 AND 1
    )

) ENGINE=InnoDB;


-- ============================================================
-- 10. VERIFICATION CHECKS TABLE
-- ============================================================

CREATE TABLE verification_checks (
    verification_check_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    application_id BIGINT UNSIGNED NOT NULL,

    document_id BIGINT UNSIGNED DEFAULT NULL,

    ai_run_id BIGINT UNSIGNED DEFAULT NULL,

    check_type ENUM(
        'FIELD_MATCH',
        'MISSING_FIELD',
        'DOCUMENT_PRESENT',
        'ACCOUNT_NAME_MATCH',
        'DOCUMENT_READABILITY',
        'OTHER'
    ) NOT NULL,

    check_key VARCHAR(100) NOT NULL,

    result ENUM(
        'PASS',
        'FAIL',
        'REVIEW'
    ) NOT NULL,

    checked_by ENUM(
        'RULE_ENGINE',
        'AI_SERVICE',
        'OFFICER'
    ) NOT NULL,

    explanation VARCHAR(1000) NOT NULL,

    checked_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (verification_check_id),

    KEY idx_checks_app_result (application_id, result),

    KEY idx_checks_doc (document_id),

    KEY idx_checks_ai_run (ai_run_id),

    CONSTRAINT fk_checks_ai_run
    FOREIGN KEY (ai_run_id)
    REFERENCES ai_processing_runs(ai_run_id),

    CONSTRAINT fk_checks_app
    FOREIGN KEY (application_id)
    REFERENCES applications(application_id),

    CONSTRAINT fk_checks_doc
    FOREIGN KEY (document_id)
    REFERENCES documents(document_id)

) ENGINE=InnoDB;


-- ============================================================
-- 11. RISK ASSESSMENTS TABLE
-- ============================================================

CREATE TABLE risk_assessments (
    risk_assessment_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    application_id BIGINT UNSIGNED NOT NULL,

    risk_score DECIMAL(5,2) NOT NULL,

    risk_level ENUM(
        'LOW',
        'MEDIUM',
        'HIGH'
    ) NOT NULL,

    model_version VARCHAR(50) NOT NULL,

    produced_by ENUM(
        'RULE_ENGINE',
        'AI_SERVICE'
    ) NOT NULL,

    summary_explanation TEXT NOT NULL,

    assessed_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (risk_assessment_id),

    KEY idx_risk_app_time (application_id, assessed_at),

    CONSTRAINT fk_risk_app
    FOREIGN KEY (application_id)
    REFERENCES applications(application_id),

    CONSTRAINT ck_risk_score
    CHECK (risk_score BETWEEN 0 AND 100)

) ENGINE=InnoDB;


-- ============================================================
-- 12. RISK FACTORS TABLE
-- ============================================================

CREATE TABLE risk_factors (
    risk_factor_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    risk_assessment_id BIGINT UNSIGNED NOT NULL,

    verification_check_id BIGINT UNSIGNED DEFAULT NULL,

    factor_code VARCHAR(100) NOT NULL,

    score_contribution DECIMAL(6,2) NOT NULL DEFAULT 0.00,

    explanation VARCHAR(1000) NOT NULL,

    PRIMARY KEY (risk_factor_id),

    KEY idx_factors_assessment (risk_assessment_id),

    KEY idx_factors_check (verification_check_id),

    CONSTRAINT fk_factors_assessment
    FOREIGN KEY (risk_assessment_id)
    REFERENCES risk_assessments(risk_assessment_id),

    CONSTRAINT fk_factors_check
    FOREIGN KEY (verification_check_id)
    REFERENCES verification_checks(verification_check_id)

) ENGINE=InnoDB;


-- ============================================================
-- 13. APPLICATION HISTORY TABLE
-- ============================================================

CREATE TABLE application_history (
    history_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    application_id BIGINT UNSIGNED NOT NULL,

    changed_by_user_id BIGINT UNSIGNED NOT NULL,

    previous_status ENUM(
        'DRAFT',
        'SUBMITTED',
        'UNDER_REVIEW',
        'NEEDS_MORE_INFO',
        'APPROVED',
        'REJECTED',
        'WITHDRAWN'
    ) DEFAULT NULL,

    new_status ENUM(
        'DRAFT',
        'SUBMITTED',
        'UNDER_REVIEW',
        'NEEDS_MORE_INFO',
        'APPROVED',
        'REJECTED',
        'WITHDRAWN'
    ) NOT NULL,

    officer_comment TEXT,

    changed_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (history_id),

    KEY idx_history_app_time (application_id, changed_at),

    KEY idx_history_actor (changed_by_user_id),

    CONSTRAINT fk_history_actor
    FOREIGN KEY (changed_by_user_id)
    REFERENCES users(user_id),

    CONSTRAINT fk_history_app
    FOREIGN KEY (application_id)
    REFERENCES applications(application_id)

) ENGINE=InnoDB;


-- ============================================================
-- 14. AUDIT LOGS TABLE
-- ============================================================

CREATE TABLE audit_logs (
    audit_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    actor_user_id BIGINT UNSIGNED DEFAULT NULL,

    application_id BIGINT UNSIGNED DEFAULT NULL,

    event_type VARCHAR(100) NOT NULL,

    entity_type VARCHAR(80) NOT NULL,

    entity_id BIGINT UNSIGNED DEFAULT NULL,

    request_id CHAR(36) DEFAULT NULL,

    details_json JSON DEFAULT NULL,

    occurred_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (audit_id),

    KEY idx_audit_app_time (application_id, occurred_at),

    KEY idx_audit_actor_time (actor_user_id, occurred_at),

    KEY idx_audit_event_time (event_type, occurred_at),

    CONSTRAINT fk_audit_actor
    FOREIGN KEY (actor_user_id)
    REFERENCES users(user_id),

    CONSTRAINT fk_audit_app
    FOREIGN KEY (application_id)
    REFERENCES applications(application_id)

) ENGINE=InnoDB;


-- ============================================================
-- 15. CONSENT RECORDS TABLE
-- ============================================================

CREATE TABLE consent_records (
    consent_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    application_id BIGINT UNSIGNED NOT NULL,

    user_id BIGINT UNSIGNED NOT NULL,

    consent_version VARCHAR(50) NOT NULL,

    acceptance_source ENUM(
        'WEB',
        'OFFICER_ASSISTED'
    ) NOT NULL DEFAULT 'WEB',

    accepted_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (consent_id),

    UNIQUE KEY uq_consent_app_user_version (
        application_id,
        user_id,
        consent_version
    ),

    KEY idx_consent_user (user_id),

    CONSTRAINT fk_consent_app
    FOREIGN KEY (application_id)
    REFERENCES applications(application_id),

    CONSTRAINT fk_consent_user
    FOREIGN KEY (user_id)
    REFERENCES users(user_id)

) ENGINE=InnoDB;


-- ============================================================
-- 16. PASSWORD RESET TOKENS TABLE
-- ============================================================

CREATE TABLE password_reset_tokens (
    token_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    user_id BIGINT UNSIGNED NOT NULL,

    token_hash BINARY(32) NOT NULL,

    expires_at DATETIME(6) NOT NULL,

    used_at DATETIME(6) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (token_id),

    UNIQUE KEY uq_password_token (token_hash),

    KEY idx_password_reset_user (user_id),

    CONSTRAINT fk_password_reset_user
    FOREIGN KEY (user_id)
    REFERENCES users(user_id)

) ENGINE=InnoDB;
