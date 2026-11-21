"""Small, explicit configuration layer for the demo service."""
from dataclasses import dataclass
from functools import lru_cache
import os

from dotenv import load_dotenv

load_dotenv()


@dataclass(frozen=True)
class Settings:
    allowed_origins: tuple[str, ...]
    max_file_bytes: int
    max_documents: int
    max_pdf_pages: int
    ocr_timeout_seconds: int


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    origins = os.getenv(
        "ALLOWED_ORIGINS",
        "http://localhost:5500,http://127.0.0.1:5500,http://localhost:8000,http://127.0.0.1:8000",
    )
    return Settings(
        allowed_origins=tuple(part.strip() for part in origins.split(",") if part.strip()),
        max_file_bytes=int(os.getenv("MAX_FILE_BYTES", "10485760")),
        max_documents=int(os.getenv("MAX_DOCUMENTS", "10")),
        max_pdf_pages=int(os.getenv("MAX_PDF_PAGES", "5")),
        ocr_timeout_seconds=int(os.getenv("OCR_TIMEOUT_SECONDS", "25")),
    )
