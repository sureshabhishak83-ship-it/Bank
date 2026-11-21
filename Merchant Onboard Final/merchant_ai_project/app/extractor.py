"""Explainable text-to-field extraction with labels and bounded patterns.

Document-specific machine learning can replace this module later; no generative
AI provider or bank system credentials are required for this prototype.
"""
import re
from app.schemas import DocumentType

LABELS: dict[str, tuple[str, ...]] = {
    "legal_name": ("legal name", "full name", "name of owner", "owner name"),
    "business_name": ("business name", "registered business name", "trading name"),
    "registration_number": ("registration number", "business registration no", "br number", "registration no"),
    "nic_number": ("nic number", "nic no", "national identity card number", "id number"),
    "address": ("registered address", "residential address", "business address", "address"),
    "account_name": ("account holder name", "account name", "name of account holder"),
    "account_no": ("account number", "account no", "a/c number"),
    "bank_name": ("bank name", "account holding bank", "bank"),
    "bank_code": ("bank code",),
    "branch_code": ("branch code",),
    "branch_name": ("branch name",),
    "contact_no": ("contact number", "telephone number", "phone number"),
}

DOCUMENT_FIELDS: dict[DocumentType, tuple[str, ...]] = {
    "national_id": ("legal_name", "nic_number", "address"),
    "business_registration": ("business_name", "registration_number", "address", "legal_name"),
    "address_proof": ("legal_name", "business_name", "address"),
    "bank_statement": ("account_name", "account_no", "bank_name", "bank_code", "branch_code", "branch_name"),
    "trade_license": ("business_name", "registration_number", "address"),
    "other": tuple(LABELS),
}


def extract_fields(text: str, doc_type: DocumentType) -> dict[str, str]:
    """Parse 'Label: Value' lines; no hallucinated fields if a label is absent."""
    result: dict[str, str] = {}
    allowed = DOCUMENT_FIELDS[doc_type]
    for raw_line in text.splitlines():
        line = re.sub(r"\s+", " ", raw_line).strip(" |\t")
        if ":" not in line:
            continue
        key, value = [part.strip() for part in line.split(":", 1)]
        normalized_label = re.sub(r"[^a-z0-9]+", " ", key.lower()).strip()
        clean_value = value.strip(" |;\t")[:400]
        if not clean_value:
            continue
        for field in allowed:
            if any(normalized_label == alias.replace("/", " ") for alias in LABELS[field]):
                result.setdefault(field, clean_value)
                break
    return result
