
/* =====================================================
   ASIA BANK MERCHANT ONBOARDING SYSTEM
   COMPLETE FRONT-END JAVASCRIPT
===================================================== */


/* =====================================================
   1. ELEMENT SELECTOR
===================================================== */

const $ = (id) => document.getElementById(id);

const loginScreen = $("loginScreen");
const forgotScreen = $("forgotScreen");
const applicationScreen = $("applicationScreen");

const merchantForm = $("merchantForm");

const steps = document.querySelectorAll(".form-step");

let currentStep = 0;


/* =====================================================
   2. DEMO LOGIN DETAILS
===================================================== */

// Temporary demo login.
// Replace with Spring Boot authentication later.

const DEMO_USERNAME = "merchant";
const DEMO_PASSWORD = "Asia@123";


/* =====================================================
   3. LOGIN FUNCTION
===================================================== */

$("loginForm").addEventListener("submit", function(event) {

    event.preventDefault();

    const username = $("username").value.trim();
    const password = $("password").value;

    if (
        username === DEMO_USERNAME &&
        password === DEMO_PASSWORD
    ) {

        sessionStorage.setItem(
            "asiaBankLoggedIn", "true"
        );

        sessionStorage.setItem(
            "asiaBankUser", username
        );

        $("loginError").textContent = "";

        showApplication();

    } else {

        $("loginError").textContent =
            "Invalid username or password.";

    }

});


/* =====================================================
   4. PASSWORD SHOW / HIDE
===================================================== */

$("togglePassword").addEventListener("click", function() {

    const passwordField = $("password");

    if (passwordField.type === "password") {

        passwordField.type = "text";

        this.textContent = "Hide";

    } else {

        passwordField.type = "password";

        this.textContent = "Show";

    }

});


/* =====================================================
   5. FORGOT PASSWORD
===================================================== */

$("forgotLink").addEventListener("click", function(event) {

    event.preventDefault();

    loginScreen.classList.add("hidden");

    forgotScreen.classList.remove("hidden");

});


$("backToLogin").addEventListener("click", function(event) {

    event.preventDefault();

    forgotScreen.classList.add("hidden");

    loginScreen.classList.remove("hidden");

});


$("forgotForm").addEventListener("submit", function(event) {

    event.preventDefault();

    const email = $("resetEmail").value.trim();

    $("resetMessage").textContent =
        "Your password reset request has been received. " +
        "A real reset link requires backend email integration.";

});


/* =====================================================
   6. SHOW MAIN APPLICATION
===================================================== */

function showApplication() {

    loginScreen.classList.add("hidden");

    forgotScreen.classList.add("hidden");

    applicationScreen.classList.remove("hidden");

    $("welcomeUser").textContent =
        "Welcome, " +
        sessionStorage.getItem("asiaBankUser");

    showPage("dashboard");

    loadSavedApplication();

}


/* =====================================================
   7. LOGOUT
===================================================== */

$("logoutBtn").addEventListener("click", function() {

    sessionStorage.removeItem("asiaBankLoggedIn");

    sessionStorage.removeItem("asiaBankUser");

    applicationScreen.classList.add("hidden");

    forgotScreen.classList.add("hidden");

    loginScreen.classList.remove("hidden");

    $("loginForm").reset();

    $("loginError").textContent = "";

});


/* =====================================================
   8. PAGE NAVIGATION
===================================================== */

function showPage(pageName) {

    document.querySelectorAll(".page").forEach(page => {

        page.classList.add("hidden");

    });

    document.querySelectorAll(".nav-btn").forEach(button => {

        button.classList.remove("active");

    });

    $(pageName + "Page").classList.remove("hidden");

    const activeButton = document.querySelector(
        `[data-page="${pageName}"]`
    );

    if (activeButton) {

        activeButton.classList.add("active");

    }

}


document.querySelectorAll(".nav-btn").forEach(button => {

    button.addEventListener("click", function() {

        showPage(this.dataset.page);

    });

});


$("startApplication").addEventListener("click", function() {

    merchantForm.reset();

    resetConditionalFields();

    currentStep = 0;

    showStep(0);

    showPage("onboarding");

});


/* =====================================================
   9. BUSINESS CATEGORY OTHER OPTION
===================================================== */

$("businessCategory").addEventListener("change", function() {

    const otherBox = $("otherCategoryBox");

    const otherInput = $("otherCategory");

    if (this.value === "Other") {

        otherBox.classList.remove("hidden");

        otherInput.required = true;

    } else {

        otherBox.classList.add("hidden");

        otherInput.required = false;

        otherInput.value = "";

    }

});


/* =====================================================
   10. BUSINESS TYPE CONDITIONAL FIELDS
===================================================== */

function updateBusinessFields() {

    const type = $("businessType").value;

    const isIndividual = type === "Individual";

    const isSole = type === "Sole Proprietor";

    const isPrivate = type === "Private Limited";


    // REGISTRATION DETAILS

    $("registrationFields").classList.toggle(
        "hidden", isIndividual
    );

    $("registrationNumber").required = !isIndividual;

    $("registrationDate").required = !isIndividual;


    // MERCHANT NAME

    $("merchantNameLabel").textContent =
        isIndividual
        ? "Merchant Full Name *"
        : "Business Owner / Representative Name *";

    $("merchantDetailsHeading").textContent =
        isIndividual
        ? "Merchant Information"
        : "Business Owner / Representative Information";


    // OWNER AND DIRECTOR DETAILS

    $("directorSection").classList.toggle(
        "hidden", isIndividual
    );


    // BUSINESS DOCUMENTS

    $("businessDocuments").classList.toggle(
        "hidden", isIndividual
    );

    $("privateDocuments").classList.toggle(
        "hidden", !isPrivate
    );


    // DOCUMENT REQUIREMENTS

    $("registrationDocument").required = !isIndividual;

    $("directorNicDocuments").required = !isIndividual;

    $("form1Document").required = isPrivate;

    $("articlesDocument").required = isPrivate;

    $("boardResolution").required = isPrivate;


    // DIRECTOR COUNT

    if (isSole) {

        $("directorCount").value = 1;

        $("directorCount").readOnly = true;

    } else if (isPrivate) {

        $("directorCount").readOnly = false;

        if (!$("directorCount").value) {
            $("directorCount").value = 1;
        }

    } else {

        $("directorCount").readOnly = false;

        $("directorCount").value = "";

    }


    generateDirectorFields();

}


$("businessType").addEventListener(
    "change", updateBusinessFields
);


/* =====================================================
   11. DYNAMIC DIRECTOR INFORMATION
===================================================== */

function generateDirectorFields() {

    const type = $("businessType").value;

    const container = $("directorContainer");

    container.innerHTML = "";


    if (
        type !== "Sole Proprietor" &&
        type !== "Private Limited"
    ) {

        return;

    }


    let count = Number($("directorCount").value);


    if (type === "Sole Proprietor") {

        count = 1;

    }


    if (
        !Number.isInteger(count) ||
        count < 1 ||
        count > 20
    ) {

        return;

    }


    for (let i = 1; i <= count; i++) {

        const section = document.createElement("div");

        section.className = "director-card";


        const heading =
            type === "Sole Proprietor"
            ? "Proprietor Details"
            : "Director " + i;


        section.innerHTML = `

            <h4>${heading}</h4>

            <label>Full Name *</label>

            <input type="text"
                   name="directorName"
                   maxlength="120"
                   required>

            <label>Residential Address *</label>

            <textarea name="directorAddress"
                      maxlength="500"
                      required></textarea>

            <label>Contact Number *</label>

            <input type="tel"
                   name="directorPhone"
                   maxlength="10"
                   pattern="0[0-9]{9}"
                   placeholder="07XXXXXXXX"
                   required>

        `;


        container.appendChild(section);

    }

}


$("directorCount").addEventListener("input", function() {

    generateDirectorFields();

});


/* =====================================================
   12. FORM STEP NAVIGATION
===================================================== */

function showStep(step) {

    steps.forEach((item, index) => {

        item.classList.toggle(
            "active",
            index === step
        );

    });


    currentStep = step;


    $("previousBtn").classList.toggle(
        "hidden",
        step === 0
    );


    $("nextBtn").classList.toggle(
        "hidden",
        step === steps.length - 1
    );


    $("submitBtn").classList.toggle(
        "hidden",
        step !== steps.length - 1
    );


    $("progressFill").style.width =
        ((step + 1) / steps.length * 100) + "%";


    $("stepText").textContent =
        "Step " + (step + 1) + " of " + steps.length;

}


/* =====================================================
   13. STEP VALIDATION
===================================================== */

function validateStep() {

    const currentFields =
        steps[currentStep].querySelectorAll(
            "input, select, textarea"
        );


    for (const field of currentFields) {

        if (field.disabled) continue;

        if (field.type === "file") continue;


        if (field.type === "checkbox") {

            if (
                field.required &&
                !field.checked
            ) {

                alert("Please accept the declaration.");

                field.focus();

                return false;

            }

            continue;

        }


        if (!field.checkValidity()) {

            field.reportValidity();

            field.focus();

            return false;

        }

    }


    // STEP 1

    if (currentStep === 0) {

        if (!$("facilityType").value) {

            alert("Please select a merchant facility type.");

            $("facilityType").focus();

            return false;

        }


        if (
            $("businessCategory").value === "Other" &&
            !$("otherCategory").value.trim()
        ) {

            alert("Please enter the business category.");

            $("otherCategory").focus();

            return false;

        }

    }


    // STEP 2

    if (currentStep === 1) {

        const nic = $("nic").value.trim();

        if (nic.length !== 12) {

            alert("NIC must contain exactly 12 characters.");

            $("nic").focus();

            return false;

        }


        const phone = $("phone").value.trim();

        if (!/^0[0-9]{9}$/.test(phone)) {

            alert("Enter a valid 10-digit Sri Lankan contact number.");

            $("phone").focus();

            return false;

        }


        const type = $("businessType").value;


        if (
            type === "Sole Proprietor" ||
            type === "Private Limited"
        ) {

            const count = Number($("directorCount").value);

            if (
                !Number.isInteger(count) ||
                count < 1 ||
                count > 20
            ) {

                alert("Enter a valid director count.");

                $("directorCount").focus();

                return false;

            }


            const directorInputs =
                $("directorContainer").querySelectorAll(
                    "input, textarea"
                );


            for (const field of directorInputs) {

                if (!field.checkValidity()) {

                    field.reportValidity();

                    field.focus();

                    return false;

                }

            }

        }

    }


    // STEP 3

    if (currentStep === 2) {

        const accountNumber =
            $("accountNumber").value.trim();

        if (
            accountNumber.length < 1 ||
            accountNumber.length > 14
        ) {

            alert("Account number cannot exceed 14 characters.");

            $("accountNumber").focus();

            return false;

        }

    }


    // STEP 4

    if (currentStep === 3) {

        if (!$("declaration").checked) {

            alert("Please accept the declaration.");

            return false;

        }

    }


    return true;

}


/* NEXT BUTTON */

$("nextBtn").addEventListener("click", function() {

    if (!validateStep()) return;

    if (currentStep < steps.length - 1) {

        showStep(currentStep + 1);

        window.scrollTo({
            top: 0,
            behavior: "smooth"
        });

    }

});


/* PREVIOUS BUTTON */

$("previousBtn").addEventListener("click", function() {

    if (currentStep > 0) {

        showStep(currentStep - 1);

        window.scrollTo({
            top: 0,
            behavior: "smooth"
        });

    }

});


/* =====================================================
   14. DOCUMENT VALIDATION
===================================================== */

function validateDocuments() {

    const type = $("businessType").value;


    const requiredDocuments = [

        $("nicDocument"),

        $("bankDocument")

    ];


    if (
        type === "Sole Proprietor" ||
        type === "Private Limited"
    ) {

        requiredDocuments.push(

            $("registrationDocument"),

            $("directorNicDocuments")

        );

    }


    if (type === "Private Limited") {

        requiredDocuments.push(

            $("form1Document"),

            $("articlesDocument"),

            $("boardResolution")

        );

    }


    // CHECK REQUIRED FILES

    for (const input of requiredDocuments) {

        if (
            !input.files ||
            input.files.length === 0
        ) {

            alert("Please upload all required documents.");

            input.focus();

            return false;

        }

    }


    // DIRECTOR NIC FILE COUNT

    if (
        type === "Sole Proprietor" ||
        type === "Private Limited"
    ) {

        const expected = Number($("directorCount").value);

        const uploaded =
            $("directorNicDocuments").files.length;


        if (uploaded < expected) {

            alert(
                "Upload at least one NIC copy for each owner/director. " +
                "Expected: " + expected +
                ", Uploaded: " + uploaded
            );

            $("directorNicDocuments").focus();

            return false;

        }

    }


    // FILE TYPE AND SIZE

    const allFiles = document.querySelectorAll(
        '#merchantForm input[type="file"]'
    );


    const maxSize = 10 * 1024 * 1024;


    const allowedTypes = [

        "application/pdf",

        "image/jpeg",

        "image/png"

    ];


    for (const input of allFiles) {

        for (const file of input.files) {

            if (file.size > maxSize) {

                alert(
                    file.name +
                    " exceeds the maximum 10 MB limit."
                );

                input.focus();

                return false;

            }


            if (!allowedTypes.includes(file.type)) {

                alert(
                    file.name +
                    " has an unsupported file format."
                );

                input.focus();

                return false;

            }

        }

    }


    return true;

}


/* =====================================================
   15. COLLECT DIRECTOR INFORMATION
===================================================== */

function collectDirectors() {

    const cards = [
        ...$("directorContainer").querySelectorAll(
            ".director-card"
        )
    ];


    return cards.map(card => ({

        name: card.querySelector(
            '[name="directorName"]'
        ).value.trim(),

        address: card.querySelector(
            '[name="directorAddress"]'
        ).value.trim(),

        phone: card.querySelector(
            '[name="directorPhone"]'
        ).value.trim()

    }));

}


/* =====================================================
   16. APPLICATION TICKET NUMBER
===================================================== */

function generateReference() {

    const timestamp = Date.now().toString().slice(-7);

    const random = Math.floor(
        100 + Math.random() * 900
    );

    return "ASB-MER-" + timestamp + random;

}


/* =====================================================
   17. COLLECT APPLICATION DATA
===================================================== */

function collectApplication(reference) {

    const type = $("businessType").value;


    const application = {

        ticketNumber: reference,

        businessName: $("businessName").value.trim(),

        tradingName: $("tradingName").value.trim(),

        businessType: type,

        businessCategory:
            $("businessCategory").value === "Other"
            ? $("otherCategory").value.trim()
            : $("businessCategory").value,

        facilityType: $("facilityType").value,


        // INDIVIDUAL WILL HAVE EMPTY REGISTRATION FIELDS

        registrationNumber:
            type === "Individual"
            ? null
            : $("registrationNumber").value.trim(),

        registrationDate:
            type === "Individual"
            ? null
            : $("registrationDate").value,


        businessAddress: $("businessAddress").value.trim(),

        district: $("district").value,


        merchantName: $("merchantName").value.trim(),

        nic: $("nic").value.trim(),

        phone: $("phone").value.trim(),

        email: $("email").value.trim(),

        residentialAddress:
            $("residentialAddress").value.trim(),


        directors: collectDirectors(),


        bankName: $("bankName").value,

        branchName: $("branchName").value.trim(),

        accountHolder: $("accountHolder").value.trim(),

        accountNumber: $("accountNumber").value.trim(),

        accountType: $("accountType").value,


        status: "Submitted",

        submittedDate: new Date().toLocaleString()

    };


    return application;

}


/* =====================================================
   18. SUBMIT APPLICATION
===================================================== */

merchantForm.addEventListener("submit", function(event) {

    event.preventDefault();


    if (!validateStep()) return;

    if (!validateDocuments()) return;


    const reference = generateReference();


    const application = collectApplication(reference);


    // Store application information for demo only.
    // Uploaded file contents are NOT stored here.

    localStorage.setItem(

        "asiaBankApplication",

        JSON.stringify(application)

    );


    // SHOW TICKET NUMBER

    $("ticketNumber").textContent = reference;

    $("successReference").textContent =
        "Ticket Number: " + reference;


    // UPDATE STATUS

    updateApplicationStatus(application);


    // SHOW SUCCESS

    $("successModal").classList.remove("hidden");

});


/* =====================================================
   19. UPDATE APPLICATION STATUS
===================================================== */

function updateApplicationStatus(application) {

    if (!application) return;


    $("ticketNumber").textContent =
        application.ticketNumber;

    $("statusBusiness").textContent =
        application.businessName;

    $("statusFacility").textContent =
        application.facilityType;

    $("statusDate").textContent =
        application.submittedDate;

    $("applicationStatus").textContent =
        application.status;

    $("dashboardStatus").textContent =
        application.status;

}


/* =====================================================
   20. LOAD SAVED APPLICATION
===================================================== */

function loadSavedApplication() {

    const saved = localStorage.getItem(
        "asiaBankApplication"
    );


    if (saved) {

        try {

            const application = JSON.parse(saved);

            updateApplicationStatus(application);

        } catch (error) {

            console.error("Unable to load application:", error);

        }

    }

}


/* =====================================================
   21. SUCCESS POPUP
===================================================== */

$("closeModal").addEventListener("click", function() {

    $("successModal").classList.add("hidden");


    merchantForm.reset();

    resetConditionalFields();


    currentStep = 0;

    showStep(0);

    showPage("status");

});


/* =====================================================
   22. RESET CONDITIONAL FIELDS
===================================================== */

function resetConditionalFields() {

    $("otherCategoryBox").classList.add("hidden");

    $("registrationFields").classList.add("hidden");

    $("directorSection").classList.add("hidden");

    $("businessDocuments").classList.add("hidden");

    $("privateDocuments").classList.add("hidden");

    $("companyFields")?.classList.add("hidden");

    $("soleFields")?.classList.add("hidden");


    $("riskResult").classList.add("hidden");


    $("directorContainer").innerHTML = "";


    $("otherCategory").required = false;

    $("registrationNumber").required = false;

    $("registrationDate").required = false;

    $("registrationDocument").required = false;

    $("directorNicDocuments").required = false;

    $("form1Document").required = false;

    $("articlesDocument").required = false;

    $("boardResolution").required = false;


    $("directorCount").readOnly = false;

    $("riskReasons").innerHTML = "";

    $("riskScore").textContent = "";

    $("riskLevel").textContent = "";

}


/* =====================================================
   23. MERCHANT RISK ANALYZER DEMONSTRATION
===================================================== */

$("runRiskBtn").addEventListener("click", function() {

    const type = $("businessType").value;


    let score = 0;

    const reasons = [];


    // BUSINESS REGISTRATION

    if (type !== "Individual") {

        if (!$("registrationNumber").value.trim()) {

            score += 15;

            reasons.push(
                "Business registration number is missing."
            );

        }


        if (!$("registrationDate").value) {

            score += 10;

            reasons.push(
                "Business registration date is missing."
            );

        }


        if (!$("registrationDocument").files.length) {

            score += 20;

            reasons.push(
                "Business registration certificate is missing."
            );

        }

    }


    // MERCHANT INFORMATION

    if (!$("merchantName").value.trim()) {

        score += 15;

        reasons.push(
            "Merchant name is missing."
        );

    }


    if (!/^0[0-9]{9}$/.test($("phone").value.trim())) {

        score += 10;

        reasons.push(
            "Contact number requires verification."
        );

    }


    // BANK INFORMATION

    if (!$("accountNumber").value.trim()) {

        score += 15;

        reasons.push(
            "Bank account number is missing."
        );

    }


    if (!$("bankDocument").files.length) {

        score += 15;

        reasons.push(
            "Bank account proof is missing."
        );

    }


    // DIRECTOR INFORMATION

    if (
        type === "Sole Proprietor" ||
        type === "Private Limited"
    ) {

        if (!$("directorNicDocuments").files.length) {

            score += 20;

            reasons.push(
                "Owner/director NIC copies are missing."
            );

        }


        const directors =
            collectDirectors();


        if (directors.length === 0) {

            score += 15;

            reasons.push(
                "Owner/director information is missing."
            );

        }

    }


    // PRIVATE LIMITED DOCUMENTS

    if (type === "Private Limited") {

        if (!$("form1Document").files.length) {

            score += 15;

            reasons.push("Form 1 is missing.");

        }


        if (!$("articlesDocument").files.length) {

            score += 15;

            reasons.push("Articles of Association is missing.");

        }


        if (!$("boardResolution").files.length) {

            score += 15;

            reasons.push("Board Resolution is missing.");

        }

    }


    score = Math.min(score, 100);


    let level;


    if (score <= 20) {

        level = "Low Risk";

    } else if (score <= 50) {

        level = "Medium Risk";

    } else {

        level = "High Risk";

    }


    // DISPLAY RESULT

    $("riskResult").classList.remove("hidden");


    $("riskLevel").textContent = level;


    $("riskScore").textContent =
        "Preliminary Risk Indicator: " +
        score + "/100";


    const list = $("riskReasons");

    list.innerHTML = "";


    if (reasons.length === 0) {

        const item = document.createElement("li");

        item.textContent =
            "No missing items were identified by the preliminary checks.";

        list.appendChild(item);

    } else {

        reasons.forEach(reason => {

            const item = document.createElement("li");

            item.textContent = reason;

            list.appendChild(item);

        });

    }

});


/* =====================================================
   24. MERCHANT ASSISTANT
===================================================== */

$("assistantToggle").addEventListener("click", function() {

    $("assistantPanel").classList.toggle("hidden");

});


$("closeAssistant").addEventListener("click", function() {

    $("assistantPanel").classList.add("hidden");

});


/* =====================================================
   25. ASSISTANT ANSWER SYSTEM
===================================================== */

function getAssistantAnswer(question) {

    const q = question.toLowerCase();


    if (
        q.includes("hello") ||
        q.includes("hi")
    ) {

        return "Hello! Welcome to Asia Bank Merchant Support. How can I help you?";

    }


    if (q.includes("individual")) {

        return "Individual merchants need merchant name, NIC, contact number, email, residential address and bank details. Business registration and director information are not required.";

    }


    if (
        q.includes("sole") ||
        q.includes("proprietor")
    ) {

        return "Sole proprietors need a business registration number, registration date, proprietor details, Business Registration Certificate, proprietor NIC copy and bank account proof.";

    }


    if (
        q.includes("private") ||
        q.includes("director")
    ) {

        return "Private Limited companies need business registration details, director names, addresses and contact numbers, directors' NIC copies, Form 1, Articles of Association, Board Resolution and bank account proof.";

    }


    if (
        q.includes("form 1") ||
        q.includes("articles") ||
        q.includes("board resolution")
    ) {

        return "Private Limited companies must provide Form 1, Articles of Association and Board Resolution.";

    }


    if (q.includes("pos")) {

        return "POS means Point of Sale. It allows merchants to accept card payments through physical payment terminals.";

    }


    if (q.includes("qr")) {

        return "QR payment allows customers to make payments by scanning a merchant QR code.";

    }


    if (
        q.includes("ipg") ||
        q.includes("internet payment")
    ) {

        return "Internet Payment Gateway allows merchants to accept online payments through websites or applications.";

    }


    if (
        q.includes("document") ||
        q.includes("upload")
    ) {

        return "Documents can be uploaded in PDF, JPG or PNG formats. The maximum allowed size is 10 MB per file.";

    }


    if (
        q.includes("ticket") ||
        q.includes("reference")
    ) {

        return "After submitting your merchant application, the system generates a unique ticket number. Keep this number for future reference.";

    }


    if (
        q.includes("risk") ||
        q.includes("assessment")
    ) {

        return "The preliminary risk assessment checks application completeness, required documents and basic information consistency.";

    }


    if (
        q.includes("status") ||
        q.includes("application")
    ) {

        return "You can view your application ticket number and current submission status through the Application Status section.";

    }


    if (
        q.includes("password") ||
        q.includes("login")
    ) {

        return "Use your registered username and password to access the portal. You can use the Forgot Password option if you need password assistance.";

    }


    return "I can assist with Individual registration, Sole Proprietor registration, Private Limited documents, POS, QR, IPG, application status and risk assessment. Please ask a specific question.";

}


/* =====================================================
   26. ADD CHAT MESSAGE
===================================================== */

function addChatMessage(message, className) {

    const messages = $("chatMessages");

    const div = document.createElement("div");

    div.className = className;

    div.textContent = message;

    messages.appendChild(div);

    messages.scrollTop = messages.scrollHeight;

}


/* =====================================================
   27. SEND ASSISTANT MESSAGE
===================================================== */

function sendAssistantMessage() {

    const input = $("chatInput");

    const question = input.value.trim();


    if (!question) return;


    addChatMessage(
        question,
        "user-message"
    );


    input.value = "";


    const answer = getAssistantAnswer(question);


    setTimeout(function() {

        addChatMessage(
            answer,
            "bot-message"
        );

    }, 400);

}


$("sendMessage").addEventListener(
    "click",
    sendAssistantMessage
);


$("chatInput").addEventListener("keydown", function(event) {

    if (event.key === "Enter") {

        sendAssistantMessage();

    }

});


/* =====================================================
   28. INITIALIZATION
===================================================== */

document.addEventListener("DOMContentLoaded", function() {

    showStep(0);


    // RESTORE LOGIN SESSION

    if (
        sessionStorage.getItem("asiaBankLoggedIn") === "true"
    ) {

        showApplication();

    }

});
