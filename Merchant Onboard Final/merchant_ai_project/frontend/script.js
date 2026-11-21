/* Merchant onboarding demo frontend.
 * This file handles navigation, validation, upload mapping and real API calls.
 * It does NOT implement production authentication or bank onboarding.
 */
(() => {
  'use strict';
  const $ = (id) => document.getElementById(id);
  const form = $('merchantForm');
  let currentStep = 1;
  let toastTimer;

  function toast(message) {
    const elem = $('toast');
    elem.textContent = message;
    elem.classList.add('visible');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => elem.classList.remove('visible'), 4800);
  }
  function screen(id) {
    document.querySelectorAll('.screen').forEach(el => el.classList.toggle('active', el.id === id));
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }
  function step(index) {
    currentStep = index;
    document.querySelectorAll('[data-panel]').forEach(el => el.classList.toggle('active', Number(el.dataset.panel) === index));
    document.querySelectorAll('[data-step-indicator]').forEach(el => el.classList.toggle('active', Number(el.dataset.stepIndicator) === index));
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }
  function fieldValue(name) {
    const field = form.elements.namedItem(name);
    if (!field) return '';
    return String(field.value || '').trim();
  }
  function businessType() {
    return form.querySelector('[name="businessType"]:checked')?.value || 'individual';
  }
  function makeGroup(label, name, placeholder) {
    const group = document.createElement('div');
    group.className = 'form-group';
    const text = document.createElement('label'); text.htmlFor = name; text.textContent = label;
    const field = document.createElement('input'); field.id = name; field.name = name;
    field.placeholder = placeholder; field.maxLength = 80; field.required = true;
    group.append(text, field); return group;
  }
  const definitions = [
    { type: 'national_id', label: 'National identity card (NIC)' },
    { type: 'business_registration', label: 'Business registration certificate' },
    { type: 'address_proof', label: 'Address proof / utility statement' },
    { type: 'bank_statement', label: 'Bank statement / account confirmation' },
  ];
  function renderUploads() {
    const type = businessType();
    const dynamic = $('dynamicBusinessFields');
    const previous = fieldValue('registrationNumber');
    dynamic.replaceChildren();
    if (type !== 'individual') {
      const group = makeGroup('Business registration number *', 'registrationNumber', 'Enter number from certificate');
      dynamic.append(group);
      group.querySelector('input').value = previous;
    }
    const container = $('documentUploads');
    container.replaceChildren();
    for (const def of definitions) {
      if (def.type === 'bank_statement') continue; // Already supplied on bank-details screen.
      if (def.type === 'business_registration' && type === 'individual') continue;
      const label = document.createElement('label');
      label.className = 'file-drop';
      const title = document.createElement('strong'); title.textContent = def.label;
      const caption = document.createElement('small'); caption.textContent = 'Select PDF, PNG or JPG (max 10 MB)';
      const input = document.createElement('input'); input.type = 'file';
      input.name = def.type; input.dataset.documentType = def.type;
      input.accept = '.pdf,.png,.jpg,.jpeg'; input.required = true;
      const name = document.createElement('span'); name.className = 'file-name'; name.textContent = 'No file selected';
      input.addEventListener('change', () => name.textContent = input.files[0]?.name || 'No file selected');
      label.append(title, caption, input, name); container.append(label);
    }
  }
  function validatePanel(n) {
    const panel = document.querySelector(`[data-panel="${n}"]`);
    for (const input of panel.querySelectorAll('input,select,textarea')) {
      if (input.disabled || input.type === 'hidden' || input.type === 'radio' && !input.checked) continue;
      if (!input.checkValidity()) {
        toast(`Check the required field: ${input.name || input.id}`);
        input.reportValidity(); input.focus(); return false;
      }
      if (input.type === 'file' && input.files[0] && input.files[0].size > 10 * 1024 * 1024) {
        toast('Each document must be 10 MB or smaller.'); input.focus(); return false;
      }
    }
    return true;
  }
  function merchantPayload() {
    const keys = ['legalName','businessName','businessCategory','facilityType','registrationNumber',
      'nicNumber','contactNo','registeredAddress','holdingBank','accountName',
      'accountNo','bankCode','branchCode','branchName'];
    const data = Object.fromEntries(keys.map(k => [k, fieldValue(k)]));
    data.businessType = businessType();
    if (data.businessCategory === 'Other') data.businessCategory = fieldValue('otherCategory');
    if (data.holdingBank === 'Other licensed bank') data.holdingBank = fieldValue('otherBankName');
    return data;
  }
  function review() {
    const data = merchantPayload(), container = $('reviewSummary');
    container.replaceChildren();
    const labels = { businessType:'Business type', legalName:'Legal name', businessName:'Business name',
      businessCategory:'Category',facilityType:'Facility',registrationNumber:'Registration no',
      nicNumber:'NIC',contactNo:'Contact', registeredAddress:'Address',holdingBank:'Holding bank',
      accountName:'Account holder',accountNo:'Account number',bankCode:'Bank code',branchCode:'Branch code' };
    for (const [key, label] of Object.entries(labels)) {
      if (!data[key]) continue;
      const row = document.createElement('div'); row.className='review-row';
      const left = document.createElement('span'); left.textContent = label;
      const value = document.createElement('strong');
      value.textContent = ['nicNumber','accountNo'].includes(key) ? '•••• ' + String(data[key]).slice(-4) : data[key];
      row.append(left, value); container.append(row);
    }
  }
  function showResult(result) {
    const attention = result.risk.attention;
    $('riskLabel').textContent = `${attention} attention • Score ${result.risk.score}/100`;
    $('riskPill').textContent = `${attention.toUpperCase()} ATTENTION`;
    $('riskPill').className = `risk-pill ${attention.toLowerCase()}`;
    $('resultTitle').textContent = 'Document screening completed';
    $('resultIntro').textContent = 'The AI-assisted prototype has checked your uploaded test documents.';
    $('riskExplanation').textContent = result.risk.disclaimer;
    const list = $('reviewList'); list.replaceChildren();
    const noteworthy = result.checks.filter(check => check.status !== 'match');
    for (const check of noteworthy.length ? noteworthy : [{status:'match', explanation:'All configured checks passed. A bank officer must still review authenticity and eligibility.'}]) {
      const row = document.createElement('div'); row.className='review-check';
      const label = document.createElement('span'); label.textContent = `${check.status.toUpperCase()} — `;
      const text = document.createTextNode(check.explanation);
      row.append(label, text); list.append(row);
    }
    $('resultIcon').textContent = attention === 'Low' ? '✓' : attention === 'Medium' ? '!' : '⚑';
    const note = document.querySelector('.result-footnote');
    note.textContent = `Next: A human reviewer should inspect the original documents. ${result.summary.mismatch} mismatches; ${result.summary.unverified} unverified checks; ${result.summary.missing_document} missing required documents.`;
    screen('resultScreen');
  }
  async function submitEvaluation() {
    const submit = $('submitApplication');
    submit.disabled = true; submit.textContent = 'Reading documents and checking…';
    try {
      const data = new FormData();
      data.append('merchant', JSON.stringify(merchantPayload()));
      const docInputs = [...document.querySelectorAll('input[data-document-type]')];
      docInputs.push($('bankStatement'));
      for (const input of docInputs) {
        const file = input?.files?.[0];
        if (!file) continue;
        data.append('doc_types', input.dataset.documentType || 'bank_statement');
        data.append('documents', file, file.name);
      }
      const response = await fetch('/api/v1/evaluate', { method:'POST', body:data });
      const body = await response.json();
      if (!response.ok) {
        const detail = typeof body.detail === 'string' ? body.detail : 'Check the submitted files or required details.';
        throw new Error(`API error ${response.status}: ${detail}`);
      }
      showResult(body);
    } catch (error) {
      toast(error.message || 'The AI service could not process the request.');
      console.error('Evaluation error:', error);
    } finally {
      submit.disabled = false; submit.textContent = 'Submit & evaluate ✦';
    }
  }
  function toggleOther(selectId, value, groupId, fieldId) {
    const select = $(selectId), group = $(groupId), field = $(fieldId);
    if (!select || !group || !field) return;
    const update = () => { const on = select.value === value;
      group.hidden = !on; field.disabled = !on; field.required = on; if (!on) field.value=''; };
    select.addEventListener('change', update); update();
  }
  $('startApplication').addEventListener('click', () => { screen('applicationScreen'); step(1); });
  $('backToLogin').addEventListener('click', () => screen('loginScreen'));
  $('toBank').addEventListener('click', () => { if (validatePanel(1)) step(2); });
  $('backToBusiness').addEventListener('click', () => step(1));
  $('toReview').addEventListener('click', () => {
    if (validatePanel(2)) { review(); step(3); }
  });
  $('backToBank').addEventListener('click', () => step(2));
  $('startAgain').addEventListener('click', () => { form.reset(); renderUploads(); step(1); screen('loginScreen'); });
  $('bankStatement').dataset.documentType = 'bank_statement';
  $('bankStatement').addEventListener('change', ev => { $('bankStatementName').textContent = ev.target.files[0]?.name || 'No file selected'; });
  document.querySelectorAll('[name="businessType"]').forEach(radio => radio.addEventListener('change', renderUploads));
  toggleOther('businessCategory', 'Other', 'otherCategoryGroup', 'otherCategory');
  toggleOther('holdingBank', 'Other licensed bank', 'otherBankGroup', 'otherBankName');
  renderUploads();
  form.addEventListener('submit', event => {
    event.preventDefault();
    if (!validatePanel(1) || !validatePanel(2) || !$('consent').checked) {
      toast('Complete the application and confirm the consent statement.'); return;
    }
    submitEvaluation();
  });
  $('loginForm').addEventListener('submit', event => { event.preventDefault();
    toast('Live account sign-in is not implemented in this student demo. Choose “Start a merchant application”.');
  });
  $('togglePassword').addEventListener('click', () => { const el=$('password');
    el.type = el.type === 'password' ? 'text' : 'password';
    $('togglePassword').textContent = el.type === 'password' ? 'Show' : 'Hide'; });
  $('forgotLink').addEventListener('click', () => $('forgotModal').hidden=false);
  $('closeForgot').addEventListener('click', () => $('forgotModal').hidden=true);
  $('forgotForm').addEventListener('submit', event => { event.preventDefault();
    $('resetMessage').textContent='Account recovery is not available in this student demo.'; });
  $('agentButton').addEventListener('click', () => $('agentPanel').hidden=!$('agentPanel').hidden);
  $('closeAgent').addEventListener('click', () => $('agentPanel').hidden=true);
  const answers = {
    documents: 'Individuals: NIC, address proof and bank statement. Registered businesses also need a business-registration certificate. Use synthetic sample documents only.',
    risk: 'Low / Medium / High is an explainable attention flag based on missing evidence, extraction gaps and field mismatches. A human officer makes all final decisions.',
    privacy: 'This academic demo processes uploaded files in memory and does not persist them. It has no production authentication. Never submit real merchant data.',
  };
  function agentMessage(text, isUser=false) { const entry=document.createElement('div');
    entry.className=`agent-message${isUser?' user':''}`; entry.textContent=text;
    $('agentMessages').append(entry); $('agentMessages').scrollTop=$('agentMessages').scrollHeight; }
  document.querySelectorAll('[data-help]').forEach(btn => btn.addEventListener('click', () => agentMessage(answers[btn.dataset.help])));
  $('agentForm').addEventListener('submit', event => { event.preventDefault();
    const query=$('agentInput').value.trim(); if (!query) return;
    agentMessage(query,true); $('agentInput').value='';
    const key = /risk|score|flag/i.test(query) ? 'risk' : /privacy|safe|secure|data/i.test(query) ? 'privacy' : 'documents';
    agentMessage(answers[key]);
  });
  const privacyNote = document.querySelector('.privacy-note');
  if (privacyNote) privacyNote.textContent = 'Student-only demonstration. Uploaded synthetic documents are processed in memory, not permanently stored. This is not an official bank portal.';
})();
