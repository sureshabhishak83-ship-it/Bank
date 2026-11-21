"""The shared pipeline used by HTTP endpoints, tests and offline evaluation."""
from time import perf_counter
from pathlib import Path

from app.document_reader import read_document
from app.extractor import extract_fields
from app.risk import assess_risk
from app.schemas import DocumentType, EvaluateResponse, ExtractedDocument, MerchantInfo
from app.verification import verify


def evaluate_application(merchant: MerchantInfo, uploads: list[tuple[DocumentType, str, bytes]]) -> EvaluateResponse:
    started = perf_counter()
    docs: list[ExtractedDocument] = []
    seen_types: set[str] = set()
    for doc_type, filename, data in uploads:
        if doc_type in seen_types and doc_type != "other":
            raise ValueError(f"Duplicate document type: {doc_type}. Upload a single file for each type.")
        seen_types.add(doc_type)
        reader = read_document(data, filename)
        fields = extract_fields(reader.text, doc_type)
        warnings = list(reader.warnings)
        if not fields:
            warnings.append("No supported labeled fields found; check image quality and document layout.")
        docs.append(ExtractedDocument(
            document_type=doc_type, filename=Path(filename).name[:140],
            extraction_method=reader.method, fields=fields, warnings=warnings,
        ))
    checks = verify(merchant, docs)
    risk = assess_risk(checks)
    counts = {status: sum(check.status == status for check in checks)
              for status in ("match", "mismatch", "missing_document", "unverified")}
    return EvaluateResponse(
        documents=docs, checks=checks, risk=risk, summary=counts,
        processing_ms=round((perf_counter() - started) * 1000, 2),
    )
