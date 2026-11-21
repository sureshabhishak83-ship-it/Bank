"""Generate 50 visibly fictional documents and truth metadata for reproducible evaluation."""
from __future__ import annotations
import copy
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from PIL import Image, ImageDraw, ImageFont
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas

OUT = ROOT / 'samples'
DOC_TYPES = ('national_id','business_registration','address_proof','bank_statement','trade_license')
LABELS = {
 'legal_name':'Legal Name', 'business_name':'Business Name',
 'registration_number':'Registration Number', 'nic_number':'NIC Number',
 'address':'Registered Address', 'account_name':'Account Holder Name',
 'account_no':'Account Number', 'bank_name':'Bank Name',
 'bank_code':'Bank Code', 'branch_code':'Branch Code', 'branch_name':'Branch Name',
}


def create_pdf(path: Path, title: str, fields: dict[str,str]):
    c = canvas.Canvas(str(path), pagesize=A4)
    c.setFont('Helvetica-Bold', 17)
    c.drawString(45, 790, 'SYNTHETIC TEST - NOT VALID DOCUMENT')
    c.setFont('Helvetica-Bold', 15)
    c.drawString(45, 746, title.replace('_',' ').title())
    c.setFont('Helvetica', 12)
    for i,(key,value) in enumerate(fields.items()):
        c.drawString(45, 702-i*31, f'{LABELS[key]}: {value}')
    c.setFont('Helvetica-Oblique', 9)
    c.drawString(45, 100, 'Educational evaluation only. All names and values are invented.')
    c.save()


def create_image(path: Path, title: str, fields: dict[str,str]):
    img = Image.new('RGB', (1850, 1250), '#ffffff')
    d = ImageDraw.Draw(img)
    font_path='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
    try:
        large=ImageFont.truetype(font_path,36)
        regular=ImageFont.truetype(font_path,31)
    except OSError:
        large=ImageFont.load_default()
        regular=large
    d.text((70,80), 'SYNTHETIC TEST - NOT VALID DOCUMENT', fill='#191919', font=large)
    d.text((70,165), title.replace('_',' ').title(), fill='#191919', font=large)
    for i,(key,value) in enumerate(fields.items()):
        d.text((70,270+i*76), f'{LABELS[key]}: {value}', fill='#000000', font=regular)
    d.text((70,1050),'EDUCATIONAL SAMPLE ONLY - FICTITIOUS VALUES',fill='#333333',font=regular)
    img.save(path)


def generate():
    OUT.mkdir(parents=True, exist_ok=True)
    manifest=[]
    for n in range(1,11):
        sid = f'{n:02d}'
        legal=f'Demo Person {sid}'
        company=f'Example Shop {sid}'
        registration=f'DEMO-BR-{sid}'
        nic=f'TESTNIC{sid}'
        address=f'{n} Sample Road Testtown'
        account=f'90000000{n:02d}'
        merchant={
            'businessType': 'private' if n%2==0 else 'sole',
            'legalName':legal, 'businessName':company,
            'businessCategory':'Retail shop', 'facilityType':'POS Only',
            'registrationNumber':registration,'nicNumber':nic,
            'contactNo':'+94 700000000','registeredAddress':address,
            'holdingBank':'Commercial Bank of Ceylon',
            'accountName':company,'accountNo':account,'bankCode':'7056',
            'branchCode':'015', 'branchName':'Testtown'
        }
        content={
            'national_id': {'legal_name':legal,'nic_number':nic,'address':address},
            'business_registration':{'business_name':company,'registration_number':registration,'address':address,'legal_name':legal},
            'address_proof':{'legal_name':legal,'business_name':company,'address':address},
            'bank_statement':{'account_name':company,'account_no':account,'bank_name':'Commercial Bank of Ceylon','bank_code':'7056','branch_code':'015','branch_name':'Testtown'},
            'trade_license':{'business_name':company,'registration_number':registration,'address':address},
        }
        docs=[]
        for dt in DOC_TYPES:
            as_png = dt=='address_proof' and n in (2,4,6,8,10)
            filename=f'merchant_{sid}_{dt}.'+('png' if as_png else 'pdf')
            (create_image if as_png else create_pdf)(OUT/filename,dt,content[dt])
            docs.append({'type':dt, 'filename':filename, 'expected_fields':content[dt]})
        altered = copy.deepcopy(merchant)
        changes=[
            ('legalName','Different Person','legal_name_id'),
            ('businessName','Different Enterprise','business_name_registration'),
            ('nicNumber','INCORRECT-ID','nic_number_id'),
            ('registeredAddress','999 Other Avenue Elsewhere','registered_address'),
            ('accountName','Another Account Owner','account_holder'),
            ('accountNo','111111111','account_number'),
            ('holdingBank','Amana Bank','bank_name'),
            ('bankCode','9999','bank_code'),
            ('branchCode','999','branch_code'),
            ('registrationNumber','WRONG-BR-000','registration_number'),
        ]
        key,wrong,check_code=changes[n-1]
        altered[key]=wrong
        manifest.append({
            'id':sid, 'clean_merchant':merchant, 'altered_merchant':altered,
            'planted_field':key, 'expected_detection_code':check_code,
            'documents':docs,
        })
    (OUT/'manifest.json').write_text(json.dumps(manifest,indent=2), encoding='utf-8')
    print('Created 50 synthetic documents: 45 PDF with embedded text; 5 PNG requiring OCR.')
    print('Created 10 clean and 10 planted-mismatch application cases in manifest.json.')

if __name__=='__main__':
    generate()
