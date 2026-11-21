-- TEAM PRIME - Merchant Onboarding database
-- Run this ONCE, after 01_create_tables.sql.
-- The registration form collects NIC, facility type and bank details, but the
-- merchants table in 01 has no columns for them. This adds those columns.
-- Rahit (database owner) should agree to this change before it is run.

USE merchant_onboarding;

ALTER TABLE merchants
    ADD COLUMN nic_number VARCHAR(12) NULL,
    ADD COLUMN facility_type VARCHAR(20) NULL,
    ADD COLUMN holding_bank VARCHAR(100) NULL,
    ADD COLUMN account_holder_name VARCHAR(150) NULL,
    ADD COLUMN account_number VARCHAR(14) NULL,
    ADD COLUMN bank_code VARCHAR(20) NULL,
    ADD COLUMN branch_code VARCHAR(20) NULL,
    ADD COLUMN branch_name VARCHAR(100) NULL;
