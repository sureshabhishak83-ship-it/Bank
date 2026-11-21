"""Validated file reading and OCR, entirely in memory; never saves uploads."""
from dataclasses import dataclass
from io import BytesIO
import shutil

import pymupdf
from PIL import Image, ImageOps, UnidentifiedImageError
import pytesseract

from app.config import get_settings


class DocumentReadError(ValueError):
    """An invalid or unreadable uploaded document, safe to return as a 422."""


@dataclass(frozen=True)
class ReadResult:
    text: str
    method: str
    warnings: list[str]


def _ocr_image(image: Image.Image) -> str:
    settings = get_settings()
    if not shutil.which("tesseract") and not pytesseract.pytesseract.tesseract_cmd:
        raise DocumentReadError("Tesseract OCR is not available. Install it and check TESSERACT_CMD.")
    try:
        image = ImageOps.exif_transpose(image)
        image = ImageOps.grayscale(image)
        image = ImageOps.autocontrast(image)
        return pytesseract.image_to_string(image, lang="eng", timeout=settings.ocr_timeout_seconds)
    except (pytesseract.TesseractNotFoundError, pytesseract.TesseractError) as exc:
        raise DocumentReadError("OCR engine is unavailable or cannot read the document.") from exc
    except RuntimeError as exc:
        raise DocumentReadError("OCR processing timed out.") from exc


def read_document(data: bytes, filename: str) -> ReadResult:
    settings = get_settings()
    if not data:
        raise DocumentReadError("The uploaded document is empty.")
    if len(data) > settings.max_file_bytes:
        raise DocumentReadError(f"File exceeds the {settings.max_file_bytes // (1024 * 1024)} MB limit.")
    lower = filename.lower()
    if lower.endswith(".pdf"):
        if not data.startswith(b"%PDF-"):
            raise DocumentReadError("This file is not a valid PDF.")
        try:
            doc = pymupdf.open(stream=data, filetype="pdf")
            with doc:
                if doc.needs_pass:
                    raise DocumentReadError("Encrypted PDF files are not supported.")
                if doc.page_count > settings.max_pdf_pages:
                    raise DocumentReadError(f"PDF exceeds {settings.max_pdf_pages} pages.")
                pages, used_ocr, used_text, warnings = [], False, False, []
                for page in doc:
                    extracted = page.get_text("text", sort=True).strip()
                    if len(extracted) >= 25:
                        pages.append(extracted)
                        used_text = True
                    else:
                        pix = page.get_pixmap(dpi=180, alpha=False)
                        if pix.width * pix.height > 16_000_000:
                            raise DocumentReadError("PDF page is too large to process safely.")
                        img = Image.open(BytesIO(pix.tobytes("png")))
                        pages.append(_ocr_image(img))
                        used_ocr = True
                text = "\n".join(pages)[:50_000]
                if not text.strip():
                    warnings.append("No readable text was detected; request a clearer scan.")
                method = "mixed" if used_ocr and used_text else "ocr" if used_ocr else "embedded_text"
                return ReadResult(text, method, warnings)
        except DocumentReadError:
            raise
        except Exception as exc:
            raise DocumentReadError("Could not open PDF. It may be damaged or unsupported.") from exc
    if lower.endswith((".png", ".jpg", ".jpeg")):
        try:
            with Image.open(BytesIO(data)) as image:
                image.verify()
            with Image.open(BytesIO(data)) as image:
                if image.width * image.height > 16_000_000:
                    raise DocumentReadError("Image is too large to process safely.")
                if image.format not in ("PNG", "JPEG"):
                    raise DocumentReadError("File content must be a genuine JPEG or PNG.")
                text = _ocr_image(image)[:50_000]
                warnings = [] if text.strip() else ["No readable text was detected; request a clearer image."]
                return ReadResult(text, "ocr", warnings)
        except DocumentReadError:
            raise
        except (UnidentifiedImageError, OSError, ValueError) as exc:
            raise DocumentReadError("Image could not be opened; upload a valid PNG or JPEG.") from exc
    raise DocumentReadError("Unsupported format. Upload PDF, JPG or PNG only.")
