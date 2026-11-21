"""Measure the prototype on synthetic samples, including 10 planted mistakes."""
import json
from pathlib import Path
import statistics
import sys

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
from app.normalization import matches
from app.pipeline import evaluate_application
from app.schemas import MerchantInfo
from scripts.generate_samples import generate


def execute():
    sample_dir=ROOT/'samples'
    if not (sample_dir/'manifest.json').exists():
        generate()
    records=json.loads((sample_dir/'manifest.json').read_text(encoding='utf-8'))
    fields_total=0
    fields_correct=0
    planted_detected=0
    clean_false_positive_checks=0
    clean_checks=0
    processing_times=[]
    per_case=[]
    for case in records:
        uploads=[(doc['type'],doc['filename'],(sample_dir/doc['filename']).read_bytes()) for doc in case['documents']]
        clean=evaluate_application(MerchantInfo(**case['clean_merchant']),uploads)
        altered=evaluate_application(MerchantInfo(**case['altered_merchant']),uploads)
        processing_times.extend((clean.processing_ms,altered.processing_ms))
        for document, expected in zip(clean.documents,case['documents']):
            for key,value in expected['expected_fields'].items():
                fields_total+=1
                observed=document.fields.get(key, '')
                kind='address' if key=='address' else 'identifier' if key in ('nic_number','registration_number','account_no','bank_code','branch_code') else 'name'
                fields_correct+=int(matches(value,observed,kind))
        target=case['expected_detection_code']
        found=any(check.code==target and check.status=='mismatch' for check in altered.checks)
        planted_detected+=int(found)
        clean_false_positive_checks+=sum(check.status=='mismatch' for check in clean.checks)
        clean_checks+=len(clean.checks)
        per_case.append({'case':case['id'],'planted_field':case['planted_field'],
                         'expected_check':target,'detected':found,
                         'clean_score':clean.risk.score,'altered_score':altered.risk.score})
    accuracy=fields_correct/fields_total if fields_total else 0
    recall=planted_detected/len(records) if records else 0
    results={
      'dataset':'Generated synthetic demonstration documents only (not real banks or customers)',
      'documents':sum(len(c['documents']) for c in records),
      'documents_embedded_pdf':45, 'documents_image_ocr':5,
      'extraction_field_total':fields_total,'extraction_field_correct':fields_correct,
      'extraction_field_accuracy_percent':round(100*accuracy,2),
      'planted_mistakes':len(records),'planted_mistakes_detected':planted_detected,
      'planted_mismatch_recall_percent':round(100*recall,2),
      'false_mismatch_flags_on_clean_cases':clean_false_positive_checks,
      'total_verification_checks_on_clean_cases':clean_checks,
      'mean_evaluation_processing_ms':round(statistics.mean(processing_times),2),
      'median_evaluation_processing_ms':round(statistics.median(processing_times),2),
      'proposal_target_extraction_90pct_met_on_synthetic':accuracy>=.9,
      'proposal_target_mistakes_8_of_10_met_on_synthetic':planted_detected>=8,
      'human_preparation_time_reduction_percent':None,
      'human_satisfaction_mean_out_of_5':None,
      'limitations':['Samples use predictable English labels; results do not generalize to real banking documents.',
                     'No actual human preparation time or user satisfaction trial was performed.',
                     'Attention scores are rule weights, not calibrated fraud probabilities.'],
      'cases':per_case,
    }
    destination=ROOT/'evaluation_results.json'
    destination.write_text(json.dumps(results,indent=2),encoding='utf-8')
    print(f"Field extraction: {fields_correct}/{fields_total} ({accuracy:.1%})")
    print(f"Planted mismatches detected: {planted_detected}/{len(records)} ({recall:.1%})")
    print(f"False mismatch flags across clean cases: {clean_false_positive_checks}")
    print(f"Mean end-to-end process: {results['mean_evaluation_processing_ms']} ms per application")
    print(f'Full metrics saved: {destination}')

if __name__=='__main__':
    execute()
