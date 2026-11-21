# Team PRIME: Merchant Onboarding Backend

Spring Boot REST API for the merchant registration form. It saves the merchant and
its uploaded documents to MySQL, and lets the team read and update merchant details.

## Folder layout

```
merchant-onboarding-backend/
  pom.xml                                   Maven project file. IntelliJ opens this.
  README.md                                 This file
  sql/
    01_create_tables.sql                    Run once (creates the database and tables)
    02_add_registration_fields.sql          Run once (NIC, facility and bank columns)
    03_add_individual_and_company_fields.sql Run once (date of birth, director and company fields)
  src/main/java/com/merchant/onboarding/
    MerchantOnboardingApplication.java      Main class (press Run here)
    controller/   MerchantController        The REST URLs
    service/      MerchantService           All registration rules
                  FileStorageService        Saves uploaded files
    dto/          RegistrationForm          Form fields sent by script.js
                  MerchantResponse, MerchantUpdateRequest, ApiError
    entity/       Merchant, Document, BusinessType
    repository/   MerchantRepository, DocumentRepository
    exception/    GlobalExceptionHandler and two exception classes
    util/         Patterns (NIC, phone, account rules), BusinessDocuments (files per type)
    config/       WebConfig (lets the HTML front end call the API)
  src/main/resources/application.properties  Database login and settings
  src/test/java/...                         Tests for the three business types
```

## 1. Open the project in IntelliJ IDEA

1. Install IntelliJ IDEA (Community Edition is fine) and a JDK 17 or newer.
   In IntelliJ, the JDK can be downloaded from the Project SDK drop-down.
2. Unzip `merchant-onboarding-backend.zip` to a normal folder (for example your Desktop).
   Use "Extract All" or 7-Zip. Do not open the .java files one by one.
3. In IntelliJ choose **File > Open**, select the `merchant-onboarding-backend` folder
   (the one that contains `pom.xml`), and click **Open**. Choose **Trust Project** if asked.
4. Wait for the progress bar at the bottom to finish. IntelliJ downloads Spring Boot
   the first time, so this can take a few minutes and needs internet.
   If errors stay red, open the **Maven** tool window (right side) and click the reload icon.
5. If getter or builder errors remain (Lombok), go to
   **Settings > Build, Execution, Deployment > Compiler > Annotation Processors**
   and tick **Enable annotation processing**. Then click **Build > Rebuild Project**.

## 2. Set up MySQL (once)

1. Run `sql/01_create_tables.sql` in MySQL Workbench.
2. Run `sql/02_add_registration_fields.sql` (Rahit must agree first).
3. Run `sql/03_add_individual_and_company_fields.sql`.
4. Open `src/main/resources/application.properties` and set `spring.datasource.username`
   and `spring.datasource.password` to your MySQL login.

## 3. Run the tests and the server

- **Tests** (no MySQL needed): right-click `src/test/java` and choose **Run 'All Tests'**.
  Expected result: all tests pass.
- **Server**: open `MerchantOnboardingApplication.java` and click the green Run arrow.
  Then open `http://localhost:8080/api/merchants` in a browser. It should show `[]`.

## 4. Run the front end

The front end is in the separate folder `merchant-onboarding-frontend` (index.html,
style.css, script.js). Start the backend first, then open `index.html` in a browser.
The form sends its data to `http://localhost:8080`.

## 5. API

| Method | URL | Purpose | Success |
|---|---|---|---|
| POST | `/api/merchants` | Register (form fields + files, sent by script.js) | 201 |
| GET | `/api/merchants` | List, newest first. Optional `?status=PENDING` | 200 |
| GET | `/api/merchants/{id}` | One merchant with its documents | 200 / 404 |
| PUT | `/api/merchants/{id}` | Update editable details (JSON body) | 200 / 404 |

Error responses always look like this, and `errors` holds one message per field:

```json
{ "timestamp": "2026-11-15T10:00:00", "status": 400,
  "message": "Please correct the highlighted fields",
  "errors": { "nicNumber": "Enter a valid NIC: 12 digits, or 9 digits followed by V/X" } }
```

## 6. Registration rules

| Rule | Individual | Sole proprietor | Private limited |
|---|---|---|---|
| Date of birth (DD/MM/YYYY) | Required | - | - |
| Business registration number and date | - | Required | Company registration number and date required |
| Number of directors | - | - | Required, at least 1 |
| Director 1 name and NIC, incorporation number, form and two references | - | - | Required |
| Files: `businessDocument0`, `businessDocument1`, ... | NIC copy, signed application | NIC copy, registration certificate, signed application | 6 company documents |
| Bank statement (`bankStatement`) | Required | Required | Required |

These lists are in `util/BusinessDocuments.java`. They must match `documentRequirements`
in `script.js`. Also required for every type: legal name, business name, category, facility
type, NIC, phone, address, bank details, and the consent checkbox.

## 7. Not built yet (next steps)

1. Login (the login screen is a demo only).
2. Officer approve or reject, with history.
3. The AI call to Zaheer's document service, and the matching checks.
4. Hiding the database password (use an environment variable) before the final demo.
5. Masking the account number on officer screens.
