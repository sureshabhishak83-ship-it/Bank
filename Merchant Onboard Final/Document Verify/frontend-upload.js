// ---- paste into script.js (outside/inside DOMContentLoaded, just before use) ----
const API = "http://localhost:8080/api/documents";

// Sends every chosen file in the form to the backend.
// merchantId should come from your Merchant member's save-application call.
async function uploadAllDocuments(merchantId) {
    const inputs = document.querySelectorAll('input[type="file"]');

    for (const input of inputs) {
        if (!input.files.length) continue;

        const fd = new FormData();
        fd.append("merchantId", merchantId);
        fd.append("documentType", input.id);      // nicUpload, signedPaper, bankStatement...
        fd.append("file", input.files[0]);

        const res = await fetch(`${API}/upload`, { method: "POST", body: fd });
        if (!res.ok) {
            const err = await res.json().catch(() => ({}));
            throw new Error(`${input.id}: ${err.error || "upload failed"}`);
        }
    }
}

// In your merchantForm submit handler, replace the fake setTimeout with:
//
//   try {
//       await uploadAllDocuments(merchantId);   // make the handler 'async'
//       showToast("Documents uploaded");
//   } catch (e) {
//       alert(e.message);
//       button.disabled = false;
//       return;
//   }

// ---- Bank officer page: list + view docs ----
async function loadDocuments(merchantId) {
    const docs = await (await fetch(`${API}/merchant/${merchantId}`)).json();
    return docs.map(d => `
        <tr>
          <td>${d.documentType}</td>
          <td><a href="${API}/${d.documentId}/file" target="_blank">${d.fileName}</a></td>
          <td>${d.verificationStatus}</td>
          <td>
            <button onclick="setStatus(${d.documentId}, 'APPROVED')">Approve</button>
            <button onclick="setStatus(${d.documentId}, 'REJECTED')">Reject</button>
          </td>
        </tr>`).join("");
}

async function setStatus(id, status) {
    await fetch(`${API}/${id}/status`, {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status, remarks: "" })
    });
}
