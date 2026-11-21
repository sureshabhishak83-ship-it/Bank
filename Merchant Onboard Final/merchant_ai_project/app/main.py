"""FastAPI transport layer. Start: uvicorn app.main:app --reload"""
from pathlib import Path
import json
import os
from typing import Annotated

from fastapi import FastAPI, File, Form, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from pydantic import ValidationError
import pytesseract

from app.config import get_settings
from app.document_reader import DocumentReadError
from app.pipeline import evaluate_application
from app.schemas import DocumentType, EvaluateResponse, MerchantInfo

settings = get_settings()
if os.getenv("TESSERACT_CMD"):
    pytesseract.pytesseract.tesseract_cmd = os.environ["TESSERACT_CMD"]

app = FastAPI(
    title="Merchant Onboarding AI Demo API",
    version="1.0.0",
    description="Local prototype. Does not approve customers, validate document authenticity, or access a live bank.",
)
app.add_middleware(
    CORSMiddleware,
    allow_origins=list(settings.allowed_origins),
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type"],
    allow_credentials=False,
)
FRONTEND = Path(__file__).resolve().parents[1] / "frontend"


@app.get("/api/v1/health")
def health() -> dict[str, str]:
    return {"status": "ok", "service": "merchant-ai-demo"}


@app.post("/api/v1/evaluate", response_model=EvaluateResponse)
async def evaluate(
    merchant: Annotated[str, Form(description="JSON merchant details matching frontend field IDs")],
    doc_types: Annotated[list[str], Form(description="One type per uploaded file, in matching order")],
    documents: Annotated[list[UploadFile], File(description="PDF, JPG, PNG files")],
) -> EvaluateResponse:
    if not documents or len(documents) > settings.max_documents:
        raise HTTPException(status_code=422, detail=f"Provide 1 to {settings.max_documents} documents.")
    if len(doc_types) != len(documents):
        raise HTTPException(status_code=422, detail="doc_types count must equal documents count.")
    try:
        parsed = MerchantInfo.model_validate(json.loads(merchant))
    except (ValueError, ValidationError, TypeError) as exc:
        raise HTTPException(status_code=422, detail="Invalid merchant JSON or missing required fields.") from exc
    supported = set(DocumentType.__args__)
    uploads: list[tuple[DocumentType, str, bytes]] = []
    for doc_type, upload in zip(doc_types, documents):
        if doc_type not in supported:
            raise HTTPException(status_code=422, detail=f"Invalid document type: {doc_type}")
        content = await upload.read(settings.max_file_bytes + 1)
        if len(content) > settings.max_file_bytes:
            raise HTTPException(status_code=413, detail="File is larger than 10 MB.")
        uploads.append((doc_type, upload.filename or "unnamed", content))
    try:
        return evaluate_application(parsed, uploads)
    except (DocumentReadError, ValueError) as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc


@app.get("/")
def frontend() -> FileResponse:
    return FileResponse(FRONTEND / "index.html")


@app.get("/style.css")
def frontend_css() -> FileResponse:
    return FileResponse(FRONTEND / "style.css", media_type="text/css")


@app.get("/script.js")
def frontend_js() -> FileResponse:
    return FileResponse(FRONTEND / "script.js", media_type="text/javascript")
