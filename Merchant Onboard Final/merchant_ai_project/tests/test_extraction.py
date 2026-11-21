from app.extractor import extract_fields
from app.normalization import matches


def test_labeled_fields_extracted_without_guessing():
    text='Legal Name: Demo Person 01\nNIC Number: TESTNIC01\nRandom: ignored\n'
    result=extract_fields(text,'national_id')
    assert result == {'legal_name':'Demo Person 01','nic_number':'TESTNIC01'}


def test_name_normalization_and_identifiers():
    assert matches('Demo  PERSON 01','demo person 01')
    assert matches('BR-2026-01','BR 2026 01','identifier')
    assert matches('5 Sample Road Colombo','5 Sample Rd, Colombo','address')
    assert not matches('Demo Person','Different Person')


def test_only_fields_for_correct_document_type_are_returned():
    fields=extract_fields('Legal Name: Demo Person\nAccount Number: 123456\n', 'national_id')
    assert 'account_no' not in fields
