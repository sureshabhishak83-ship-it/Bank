-- TEAM PRIME - Merchant Onboarding database
-- Run this ONCE, after 02_add_registration_fields.sql.
-- The front end asks for a date of birth (individual) and director and
-- company reference details (private limited). These columns store them.

USE merchant_onboarding;

ALTER TABLE merchants
    ADD COLUMN date_of_birth DATE NULL,
    ADD COLUMN director1_name VARCHAR(150) NULL,
    ADD COLUMN director1_nic VARCHAR(12) NULL,
    ADD COLUMN incorporation_number VARCHAR(100) NULL,
    ADD COLUMN company_form_reference VARCHAR(100) NULL,
    ADD COLUMN articles_reference VARCHAR(100) NULL,
    ADD COLUMN board_resolution_reference VARCHAR(100) NULL;
