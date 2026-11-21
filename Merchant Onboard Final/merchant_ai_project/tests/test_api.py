import json
from io import BytesIO

from fastapi.testclient import TestClient
from reportlab.pdfgen import canvas
from app.main import app

client=TestClient(app)


def test_health():
    res=client.get('/api/v1/health')
    assert res.status_code==200 and res.json()['status']=='ok'


def pdf_bytes():
    buffer=BytesIO()
    page=canvas.Canvas(buffer)
    page.drawString(50,750,'SYNTHETIC TEST DOCUMENT')
    page.drawString(50,700,'Legal Name: Demo Person')
    page.drawString(50,670,'NIC Number: TESTNIC')
    page.save()
    return buffer.getvalue()


def test_evaluate_extracts_pdf_and_reports_missing_docs():
    merchant={'legalName':'Demo Person','businessName':'Example Shop','businessType':'individual','nicNumber':'TESTNIC'}
    response=client.post('/api/v1/evaluate',data={'merchant':json.dumps(merchant),'doc_types':'national_id'},
                         files={'documents':('identity.pdf',pdf_bytes(),'application/pdf')})
    assert response.status_code==200, response.text
    body=response.json()
    assert body['documents'][0]['fields']['nic_number']=='TESTNIC'
    assert body['summary']['missing_document']==2


def test_corrupted_upload_rejected():
    merchant={'legalName':'Demo Person','businessName':'Example Shop'}
    response=client.post('/api/v1/evaluate',data={'merchant':json.dumps(merchant),'doc_types':'national_id'},
                         files={'documents':('identity.pdf',b'FAKE PDF BYTES','application/pdf')})
    assert response.status_code==422


def test_bad_merchant_data_rejected():
    response=client.post('/api/v1/evaluate',data={'merchant':'not JSON','doc_types':'national_id'},
                         files={'documents':('identity.pdf',pdf_bytes(),'application/pdf')})
    assert response.status_code==422
