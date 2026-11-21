from app.schemas import MerchantInfo, ExtractedDocument
from app.verification import verify


def sample_merchant():
    return MerchantInfo(businessType='private',legalName='Demo Person',businessName='Example Shop',
                        nicNumber='TESTNIC',registeredAddress='1 Demo Road',accountName='Example Shop',
                        holdingBank='Commercial Bank of Ceylon',accountNo='900001',
                        registrationNumber='BR 0001')


def test_missing_documents_flagged():
    checks=verify(sample_merchant(),[])
    assert sum(c.status=='missing_document' for c in checks)==4


def test_field_mismatch_is_reported_without_exposing_sensitive_values():
    docs=[ExtractedDocument(document_type='national_id',filename='a.pdf',extraction_method='embedded_text',
                            fields={'legal_name':'Different Name','nic_number':'TESTNIC'})]
    checks=verify(sample_merchant(),docs)
    mismatch=next(c for c in checks if c.code=='legal_name_id')
    assert mismatch.status=='mismatch'
    assert 'Different Name' not in mismatch.explanation
