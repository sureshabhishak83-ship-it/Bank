from app.risk import assess_risk
from app.schemas import VerificationCheck


def check(status, severity='major'):
    return VerificationCheck(code='test',field='name',document_type='national_id',
                             status=status,severity=severity, explanation='Check description.')


def test_low_attention_when_all_checks_match():
    outcome=assess_risk([check('match')])
    assert outcome.score==0 and outcome.attention=='Low'


def test_high_attention_when_multiple_critical_issues():
    outcome=assess_risk([check('missing_document','critical') for _ in range(3)])
    assert outcome.score==72 and outcome.attention=='High'


def test_score_is_capped_at_100():
    assert assess_risk([check('missing_document') for _ in range(8)]).score==100
