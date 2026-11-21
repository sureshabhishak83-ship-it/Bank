"""Verification rules; every missing, matched and conflicting field is auditable."""
from app.normalization import matches
from app.schemas import ExtractedDocument, MerchantInfo, VerificationCheck

REQUIRED_DOCUMENTS = {
    "individual": ("national_id", "address_proof", "bank_statement"),
    "sole": ("national_id", "business_registration", "address_proof", "bank_statement"),
    "private": ("national_id", "business_registration", "address_proof", "bank_statement"),
}


def verify(merchant: MerchantInfo, documents: list[ExtractedDocument]) -> list[VerificationCheck]:
    by_type = {item.document_type: item for item in documents}
    checks: list[VerificationCheck] = []

    def add(code: str, field: str, doc_type: str, expected: str, doc_field: str,
            kind: str = "name", severity: str = "major", candidates: tuple[str, ...] = ()) -> None:
        doc = by_type.get(doc_type)
        if doc is None:
            # A separate missing_document check already records this condition.
            return
        observed = doc.fields.get(doc_field, "")
        if not expected or not observed:
            checks.append(VerificationCheck(
                code=code, field=field, document_type=doc_type,
                status="unverified", severity=severity,
                explanation=f"Cannot verify {field.replace('_', ' ')}: the application or {doc_type.replace('_', ' ')} lacks a readable value.",
            ))
        elif any(matches(candidate, observed, kind) for candidate in (expected,) + candidates if candidate):
            checks.append(VerificationCheck(
                code=code, field=field, document_type=doc_type, status="match", severity=severity,
                explanation=f"{field.replace('_', ' ').capitalize()} agrees with {doc_type.replace('_', ' ')}.",
            ))
        else:
            checks.append(VerificationCheck(
                code=code, field=field, document_type=doc_type, status="mismatch", severity=severity,
                explanation=f"{field.replace('_', ' ').capitalize()} differs from {doc_type.replace('_', ' ')}; a bank officer should confirm the correct details.",
            ))

    for doc_type in REQUIRED_DOCUMENTS[merchant.businessType]:
        if doc_type not in by_type:
            checks.append(VerificationCheck(
                code=f"missing_{doc_type}", field="document", document_type=doc_type,
                status="missing_document", severity="critical",
                explanation=f"Required {doc_type.replace('_', ' ')} was not supplied.",
            ))

    add("legal_name_id", "legal_name", "national_id", merchant.legalName, "legal_name")
    add("nic_number_id", "nic_number", "national_id", merchant.nicNumber, "nic_number", kind="identifier")
    add("registered_address", "registered_address", "address_proof", merchant.registeredAddress, "address", kind="address")
    if merchant.businessType != "individual" or "business_registration" in by_type:
        add("business_name_registration", "business_name", "business_registration", merchant.businessName, "business_name")
        add("registration_number", "registration_number", "business_registration", merchant.registrationNumber, "registration_number", kind="identifier")
    add("account_holder", "account_name", "bank_statement", merchant.accountName, "account_name")
    add("account_number", "account_number", "bank_statement", merchant.accountNo, "account_no", kind="identifier")
    add("bank_name", "bank_name", "bank_statement", merchant.holdingBank, "bank_name", severity="minor")
    if merchant.bankCode:
        add("bank_code", "bank_code", "bank_statement", merchant.bankCode, "bank_code", kind="identifier", severity="minor")
    if merchant.branchCode:
        add("branch_code", "branch_code", "bank_statement", merchant.branchCode, "branch_code", kind="identifier", severity="minor")
    return checks
