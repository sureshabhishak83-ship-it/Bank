"""Conservative normalization. It reduces harmless differences, not identity controls."""
import re
import unicodedata
from difflib import SequenceMatcher


ADDRESS_ALIASES = {
    "street": "st", "road": "rd", "avenue": "ave", "number": "no",
}


def tokens(value: str) -> list[str]:
    value = unicodedata.normalize("NFKC", value or "").casefold()
    value = re.sub(r"[^\w\s]", " ", value, flags=re.UNICODE)
    return [x for x in value.split() if x]


def normalize_name(value: str) -> str:
    # Never drop business suffixes or names; that can mask genuine discrepancies.
    return " ".join(tokens(value))


def normalize_address(value: str) -> str:
    return " ".join(ADDRESS_ALIASES.get(x, x) for x in tokens(value))


def normalize_identifier(value: str) -> str:
    return re.sub(r"[^A-Z0-9]", "", unicodedata.normalize("NFKC", value or "").upper())


def matches(left: str, right: str, kind: str = "name") -> bool:
    if not left or not right:
        return False
    if kind == "identifier":
        return normalize_identifier(left) == normalize_identifier(right)
    if kind == "address":
        a, b = normalize_address(left), normalize_address(right)
        return a == b or (bool(a) and bool(b) and SequenceMatcher(None, a, b).ratio() >= 0.94)
    a, b = normalize_name(left), normalize_name(right)
    # Identical normalized names only; approximate names are for manual review.
    return a == b
