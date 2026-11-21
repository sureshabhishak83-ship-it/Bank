"""Transparent attention scoring, not an automatic bank approval or fraud classifier."""
from app.schemas import RiskAssessment, VerificationCheck

WEIGHTS = {
    "missing_document": 24,
    "mismatch": {"critical": 25, "major": 22, "minor": 12},
    "unverified": {"critical": 14, "major": 9, "minor": 5},
}


def assess_risk(checks: list[VerificationCheck]) -> RiskAssessment:
    score = 0
    reasons: list[str] = []
    for check in checks:
        if check.status == "match":
            continue
        if check.status == "missing_document":
            weight = WEIGHTS["missing_document"]
        else:
            weight = WEIGHTS[check.status][check.severity]
        score += weight
        reasons.append(f"+{weight} points: {check.explanation}")
    score = min(100, score)
    attention = "High" if score >= 50 else "Medium" if score >= 20 else "Low"
    if not reasons:
        reasons = ["All configured checks passed; authenticity and identity still require officer review."]
    return RiskAssessment(score=score, attention=attention, reasons=reasons)
