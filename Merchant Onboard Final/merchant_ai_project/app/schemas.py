"""Input and output schemas shared by the pipeline and FastAPI."""
from typing import Literal
from pydantic import BaseModel, ConfigDict, Field, field_validator

DocumentType = Literal[
    "national_id", "business_registration", "address_proof",
    "bank_statement", "trade_license", "other"
]
BusinessType = Literal["individual", "sole", "private"]
CheckStatus = Literal["match", "mismatch", "missing_document", "unverified"]


class MerchantInfo(BaseModel):
    model_config = ConfigDict(extra="ignore", populate_by_name=True)
    businessType: BusinessType = "individual"
    legalName: str = Field(min_length=1, max_length=180)
    businessName: str = Field(min_length=1, max_length=180)
    businessCategory: str = Field(default="", max_length=150)
    facilityType: str = Field(default="", max_length=80)
    registrationNumber: str = Field(default="", max_length=80)
    nicNumber: str = Field(default="", max_length=40)
    contactNo: str = Field(default="", max_length=50)
    registeredAddress: str = Field(default="", max_length=400)
    holdingBank: str = Field(default="", max_length=150)
    accountName: str = Field(default="", max_length=180)
    accountNo: str = Field(default="", max_length=40)
    bankCode: str = Field(default="", max_length=40)
    branchCode: str = Field(default="", max_length=40)
    branchName: str = Field(default="", max_length=180)

    @field_validator("legalName", "businessName", mode="before")
    @classmethod
    def strip_required(cls, value):
        return value.strip() if isinstance(value, str) else value


class ExtractedDocument(BaseModel):
    document_type: DocumentType
    filename: str
    extraction_method: Literal["embedded_text", "ocr", "mixed", "none"]
    fields: dict[str, str] = Field(default_factory=dict)
    warnings: list[str] = Field(default_factory=list)
    # Full raw OCR text is not exposed by default to reduce accidental disclosure.


class VerificationCheck(BaseModel):
    code: str
    field: str
    document_type: str
    status: CheckStatus
    severity: Literal["critical", "major", "minor"]
    explanation: str
    # Deliberately omit sensitive values like NIC and account number.


class RiskAssessment(BaseModel):
    score: int = Field(ge=0, le=100)
    attention: Literal["Low", "Medium", "High"]
    reasons: list[str]
    disclaimer: str = (
        "Prototype attention flag only. This is not a fraud finding, identity proof, "
        "account ownership verification, or automatic bank approval. "
        "A bank officer must review and decide."
    )


class EvaluateResponse(BaseModel):
    documents: list[ExtractedDocument]
    checks: list[VerificationCheck]
    risk: RiskAssessment
    summary: dict[str, int]
    processing_ms: float
