# Team Prime — Chen ERD relationship index

Cardinality is shown at both entity ends. `0..N` means zero or many; `0..1` means optional one; `1` means exactly one.

## 01 Identity & Merchant
- **users — CREATES — merchants:** users end `1`, merchants end `0..N`
- **merchants — HAS PEOPLE — merchant_people:** merchants end `1`, merchant_people end `0..N`

## 02 Application & Settlement
- **users — SUBMITS — applications:** users end `0..N`, applications end `1`
- **users — ASSIGNED TO — applications:** users end `0..N`, applications end `0..1`
- **merchants — OWNS / REQUESTS — applications:** merchants end `0..N`, applications end `1`
- **applications — SETTLES VIA — bank_accounts:** applications end `1`, bank_accounts end `0..1`

## 03 Documents & OCR
- **users — UPLOADED BY — documents:** users end `0..N`, documents end `1`
- **merchant_people — ATTACHED TO PERSON — documents:** merchant_people end `0..N`, documents end `0..1`
- **applications — BELONGS TO APP — documents:** applications end `0..N`, documents end `1`
- **documents — OCR PROCESSED BY — ai_processing_runs:** documents end `0..N`, ai_processing_runs end `1`
- **ai_processing_runs — YIELDS FIELDS — extracted_fields:** ai_processing_runs end `0..N`, extracted_fields end `1`

## 04 Verification & Risk
- **applications — HAS CHECKS — verification_checks:** applications end `0..N`, verification_checks end `1`
- **documents — EVIDENCE DOCUMENT — verification_checks:** documents end `0..N`, verification_checks end `0..1`
- **ai_processing_runs — SOURCE OCR RUN — verification_checks:** ai_processing_runs end `0..N`, verification_checks end `0..1`
- **applications — ASSESSED BY — risk_assessments:** applications end `0..N`, risk_assessments end `1`
- **risk_assessments — HAS FACTORS — risk_factors:** risk_assessments end `0..N`, risk_factors end `1`
- **verification_checks — EXPLAINS FACTOR — risk_factors:** verification_checks end `0..N`, risk_factors end `0..1`

## 05 Application History
- **applications — HAS HISTORY — application_history:** applications end `0..N`, application_history end `1`
- **users — CHANGED BY — application_history:** users end `0..N`, application_history end `1`

## 06 Consent Records
- **applications — HAS CONSENT — consent_records:** applications end `0..N`, consent_records end `1`
- **users — GIVEN BY — consent_records:** users end `0..N`, consent_records end `1`

## 07 Audit Logs
- **applications — HAS AUDIT EVENTS — audit_logs:** applications end `0..N`, audit_logs end `0..1`
- **users — PERFORMED BY — audit_logs:** users end `0..N`, audit_logs end `0..1`

## Design notes
- `applications` to `bank_accounts` is **optional one-to-one**: an application can have zero or one settlement account, while every bank-account record belongs to exactly one application. The database enforces this through a unique constraint on `bank_accounts.application_id`.
- All nullable foreign keys are reflected as `0..1` at the child entity end: `applications.assigned_officer_id`, `documents.person_id`, `verification_checks.document_id`, `verification_checks.ai_run_id`, `risk_factors.verification_check_id`, and both `audit_logs` references.
- The diagram covers all 14 tables and all 23 foreign-key relationships from `01_schema.sql`.