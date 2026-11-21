package com.merchant.onboarding.service;

import com.merchant.onboarding.dto.MerchantResponse;
import com.merchant.onboarding.dto.MerchantUpdateRequest;
import com.merchant.onboarding.dto.RegistrationForm;
import com.merchant.onboarding.entity.BusinessType;
import com.merchant.onboarding.entity.Document;
import com.merchant.onboarding.entity.Merchant;
import com.merchant.onboarding.exception.ResourceNotFoundException;
import com.merchant.onboarding.exception.ValidationFailedException;
import com.merchant.onboarding.repository.DocumentRepository;
import com.merchant.onboarding.repository.MerchantRepository;
import com.merchant.onboarding.util.BusinessDocuments;
import com.merchant.onboarding.util.Patterns;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.ResolverStyle;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * The business logic for merchant applications: registration (with the rules for
 * each business type), retrieve, list and update.
 */
@Service
public class MerchantService {

    static final String PENDING = "PENDING";

    private static final String OTHER_CATEGORY = "Other";
    private static final String OTHER_BANK = "Other licensed bank";
    private static final String BANK_STATEMENT = "bankStatement";
    private static final String BANK_STATEMENT_LABEL = "Bank statement";

    /** Dates as shown on the form: DD/MM/YYYY. Accepts 5/3/1985 and 05/03/1985. */
    private static final DateTimeFormatter DAY_MONTH_YEAR =
            DateTimeFormatter.ofPattern("d/M/uuuu").withResolverStyle(ResolverStyle.STRICT);

    private final MerchantRepository merchantRepository;
    private final DocumentRepository documentRepository;
    private final FileStorageService fileStorageService;

    public MerchantService(MerchantRepository merchantRepository,
                           DocumentRepository documentRepository,
                           FileStorageService fileStorageService) {
        this.merchantRepository = merchantRepository;
        this.documentRepository = documentRepository;
        this.fileStorageService = fileStorageService;
    }

    // ------------------------------------------------------------------
    // Registration
    // ------------------------------------------------------------------

    /**
     * @param form  the text fields of the form
     * @param files every uploaded file, keyed by its input name (bankStatement, businessDocument0, ...)
     */
    @Transactional
    public MerchantResponse register(RegistrationForm form, Map<String, MultipartFile> files) {
        Map<String, String> errors = new LinkedHashMap<>();

        BusinessType type = BusinessType.ofFormValue(form.getBusinessType());
        if (type == null) {
            errors.put("businessType", "Choose a business type");
        }

        checkCommonFields(form, errors);
        if (type != null) {
            checkBusinessFields(form, type, errors);
            checkFiles(type, files, errors);
        }

        if (!errors.isEmpty()) {
            throw new ValidationFailedException(errors);
        }

        Merchant saved = merchantRepository.save(buildMerchant(form, type));
        Long merchantId = saved.getMerchantId();

        List<String> required = BusinessDocuments.requiredFor(type);
        for (int i = 0; i < required.size(); i++) {
            storeDocument(merchantId, required.get(i), files.get(BusinessDocuments.inputName(i)));
        }
        storeDocument(merchantId, BANK_STATEMENT_LABEL, files.get(BANK_STATEMENT));

        return toResponse(saved);
    }

    /** Rules that apply to every business type. */
    private void checkCommonFields(RegistrationForm f, Map<String, String> e) {
        require(e, "legalName", f.getLegalName(), "Legal name is required");
        checkLength(e, "legalName", f.getLegalName(), 150);

        require(e, "businessName", f.getBusinessName(), "Business name is required");
        checkLength(e, "businessName", f.getBusinessName(), 150);

        require(e, "businessCategory", f.getBusinessCategory(), "Business category is required");
        if (OTHER_CATEGORY.equals(f.getBusinessCategory())) {
            require(e, "otherCategory", f.getOtherCategory(), "Enter your business category");
        }
        checkLength(e, "otherCategory", f.getOtherCategory(), 100);

        requireMatch(e, "facilityType", f.getFacilityType(), Patterns.FACILITY,
                "Choose a facility type");
        requireMatch(e, "nicNumber", f.getNicNumber(), Patterns.NIC,
                "Enter a valid NIC: 12 digits, or 9 digits followed by V/X");
        requireMatch(e, "contactNo", f.getContactNo(), Patterns.PHONE,
                "Enter a valid Sri Lankan mobile number, e.g. +94 71 234 5678");

        require(e, "registeredAddress", f.getRegisteredAddress(), "Address is required");
        checkLength(e, "registeredAddress", f.getRegisteredAddress(), 2000);

        require(e, "holdingBank", f.getHoldingBank(), "Choose the account-holding bank");
        if (OTHER_BANK.equals(f.getHoldingBank())) {
            require(e, "otherBankName", f.getOtherBankName(), "Enter the bank name");
        }
        checkLength(e, "otherBankName", f.getOtherBankName(), 100);

        require(e, "accountName", f.getAccountName(), "Account holder name is required");
        checkLength(e, "accountName", f.getAccountName(), 150);

        requireMatch(e, "accountNo", f.getAccountNo(), Patterns.ACCOUNT_NUMBER,
                "Account number must be 1 to 14 digits");

        require(e, "bankCode", f.getBankCode(), "Bank code is required");
        checkLength(e, "bankCode", f.getBankCode(), 20);

        require(e, "branchCode", f.getBranchCode(), "Branch code is required");
        checkLength(e, "branchCode", f.getBranchCode(), 20);

        checkLength(e, "branchName", f.getBranchName(), 100);

        if (!isTrue(f.getConsent())) {
            e.put("consent", "Please confirm that the application information is accurate");
        }
    }

    /** Rules that depend on the business type. */
    private void checkBusinessFields(RegistrationForm f, BusinessType type, Map<String, String> e) {
        switch (type) {
            case INDIVIDUAL -> checkPastDate(e, "dateOfBirth", f.getDateOfBirth(), "Date of birth");

            case SOLE_PROPRIETOR -> {
                require(e, "registrationNumber", f.getRegistrationNumber(),
                        "Business registration number is required");
                checkLength(e, "registrationNumber", f.getRegistrationNumber(), 100);
                checkPastDate(e, "registrationDate", f.getRegistrationDate(), "Registration date");
            }

            case PRIVATE_LIMITED -> {
                require(e, "companyRegistration", f.getCompanyRegistration(),
                        "Company registration number is required");
                checkLength(e, "companyRegistration", f.getCompanyRegistration(), 100);
                checkPastDate(e, "companyRegistrationDate", f.getCompanyRegistrationDate(),
                        "Company registration date");
                checkDirectorCount(e, f.getDirectorCount());
                require(e, "director1", f.getDirector1(), "Director 1 name is required");
                checkLength(e, "director1", f.getDirector1(), 150);
                requireMatch(e, "director1NIC", f.getDirector1NIC(), Patterns.NIC,
                        "Enter a valid director NIC: 12 digits, or 9 digits followed by V/X");
                require(e, "incorporationNumber", f.getIncorporationNumber(),
                        "Certificate of incorporation number is required");
                checkLength(e, "incorporationNumber", f.getIncorporationNumber(), 100);
                require(e, "companyForm", f.getCompanyForm(),
                        "Form 1 / Form 15 reference is required");
                checkLength(e, "companyForm", f.getCompanyForm(), 100);
                require(e, "articlesReference", f.getArticlesReference(),
                        "Articles of association reference is required");
                checkLength(e, "articlesReference", f.getArticlesReference(), 100);
                require(e, "boardResolution", f.getBoardResolution(),
                        "Board resolution reference is required");
                checkLength(e, "boardResolution", f.getBoardResolution(), 100);
            }
        }
    }

    /** Every required upload for this business type must be present and valid. */
    private void checkFiles(BusinessType type, Map<String, MultipartFile> files, Map<String, String> e) {
        List<String> required = BusinessDocuments.requiredFor(type);
        for (int i = 0; i < required.size(); i++) {
            String field = BusinessDocuments.inputName(i);
            checkFile(e, field, files.get(field), required.get(i) + " is required");
        }
        checkFile(e, BANK_STATEMENT, files.get(BANK_STATEMENT), "Bank statement is required");
    }

    private void checkFile(Map<String, String> e, String field, MultipartFile file, String missingMessage) {
        if (file == null || file.isEmpty()) {
            e.put(field, missingMessage);
            return;
        }
        String problem = fileStorageService.validationError(file);
        if (problem != null) {
            e.put(field, problem);
        }
    }

    private void storeDocument(Long merchantId, String documentType, MultipartFile file) {
        String storedPath = fileStorageService.store(file, merchantId);
        documentRepository.save(new Document(merchantId, documentType, file.getOriginalFilename(), storedPath));
    }

    /** Turns the validated form into a Merchant entity. */
    private Merchant buildMerchant(RegistrationForm f, BusinessType type) {
        Merchant m = new Merchant();
        m.setBusinessType(type);
        m.setLegalName(clean(f.getLegalName()));
        m.setBusinessName(clean(f.getBusinessName()));
        m.setBusinessCategory(OTHER_CATEGORY.equals(f.getBusinessCategory())
                ? clean(f.getOtherCategory())
                : clean(f.getBusinessCategory()));
        m.setFacilityType(clean(f.getFacilityType()));
        m.setNicNumber(clean(f.getNicNumber()).toUpperCase());
        m.setContactNumber(normalisePhone(f.getContactNo()));
        m.setBusinessAddress(clean(f.getRegisteredAddress()));
        m.setHoldingBank(OTHER_BANK.equals(f.getHoldingBank())
                ? clean(f.getOtherBankName())
                : clean(f.getHoldingBank()));
        m.setAccountHolderName(clean(f.getAccountName()));
        m.setAccountNumber(clean(f.getAccountNo()));
        m.setBankCode(clean(f.getBankCode()));
        m.setBranchCode(clean(f.getBranchCode()));
        m.setBranchName(clean(f.getBranchName()));
        m.setApplicationStatus(PENDING);

        switch (type) {
            case INDIVIDUAL -> m.setDateOfBirth(parseDate(f.getDateOfBirth()));

            case SOLE_PROPRIETOR -> {
                m.setRegistrationNumber(clean(f.getRegistrationNumber()));
                m.setRegistrationDate(parseDate(f.getRegistrationDate()));
            }

            case PRIVATE_LIMITED -> {
                m.setRegistrationNumber(clean(f.getCompanyRegistration()));
                m.setRegistrationDate(parseDate(f.getCompanyRegistrationDate()));
                m.setNumberOfDirectors(Integer.parseInt(f.getDirectorCount().trim()));
                m.setDirector1Name(clean(f.getDirector1()));
                m.setDirector1Nic(clean(f.getDirector1NIC()).toUpperCase());
                m.setIncorporationNumber(clean(f.getIncorporationNumber()));
                m.setCompanyFormReference(clean(f.getCompanyForm()));
                m.setArticlesReference(clean(f.getArticlesReference()));
                m.setBoardResolutionReference(clean(f.getBoardResolution()));
            }
        }
        return m;
    }

    // ------------------------------------------------------------------
    // Retrieve, list and update
    // ------------------------------------------------------------------

    @Transactional(readOnly = true)
    public MerchantResponse getById(Long id) {
        return toResponse(findOrThrow(id));
    }

    /** All merchants, newest first. Optionally only those with a given status, e.g. PENDING. */
    @Transactional(readOnly = true)
    public List<MerchantResponse> list(String status) {
        Sort newestFirst = Sort.by(Sort.Direction.DESC, "createdAt");
        List<Merchant> merchants = (status == null || status.isBlank())
                ? merchantRepository.findAll(newestFirst)
                : merchantRepository.findByApplicationStatus(status.trim().toUpperCase(), newestFirst);
        return merchants.stream().map(this::toResponse).toList();
    }

    @Transactional
    public MerchantResponse update(Long id, MerchantUpdateRequest r) {
        Merchant merchant = findOrThrow(id);

        merchant.setBusinessName(clean(r.businessName()));
        merchant.setBusinessCategory(clean(r.businessCategory()));
        merchant.setFacilityType(clean(r.facilityType()));
        merchant.setContactNumber(normalisePhone(r.contactNumber()));
        merchant.setEmail(clean(r.email()));
        merchant.setBusinessAddress(clean(r.businessAddress()));
        merchant.setHoldingBank(clean(r.holdingBank()));
        merchant.setAccountHolderName(clean(r.accountHolderName()));
        merchant.setAccountNumber(clean(r.accountNumber()));
        merchant.setBankCode(clean(r.bankCode()));
        merchant.setBranchCode(clean(r.branchCode()));
        merchant.setBranchName(clean(r.branchName()));

        return toResponse(merchantRepository.save(merchant));
    }

    // ------------------------------------------------------------------
    // Helpers
    // ------------------------------------------------------------------

    private Merchant findOrThrow(Long id) {
        return merchantRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Merchant " + id + " was not found"));
    }

    private MerchantResponse toResponse(Merchant merchant) {
        return MerchantResponse.from(merchant, documentRepository.findByMerchantId(merchant.getMerchantId()));
    }

    private static void require(Map<String, String> e, String field, String value, String message) {
        if (isBlank(value)) {
            e.put(field, message);
        }
    }

    private static void requireMatch(Map<String, String> e, String field, String value,
                                     String regex, String message) {
        if (isBlank(value) || !value.trim().matches(regex)) {
            e.put(field, message);
        }
    }

    private static void checkLength(Map<String, String> e, String field, String value, int max) {
        if (value != null && value.trim().length() > max) {
            e.put(field, "Must be " + max + " characters or fewer");
        }
    }

    private static void checkPastDate(Map<String, String> e, String field, String value, String label) {
        if (isBlank(value)) {
            e.put(field, label + " is required");
            return;
        }
        LocalDate date;
        try {
            date = LocalDate.parse(value.trim(), DAY_MONTH_YEAR);
        } catch (DateTimeParseException ex) {
            e.put(field, label + " must be in the format DD/MM/YYYY");
            return;
        }
        if (date.isAfter(LocalDate.now())) {
            e.put(field, label + " cannot be in the future");
        }
    }

    private static void checkDirectorCount(Map<String, String> e, String value) {
        if (isBlank(value)) {
            e.put("directorCount", "Number of directors is required");
            return;
        }
        String count = value.trim();
        if (!count.matches("\\d{1,2}") || Integer.parseInt(count) < 1) {
            e.put("directorCount", "Enter a number of directors of at least 1");
        }
    }

    /** Only call this after checkPastDate has passed for the same value. */
    private static LocalDate parseDate(String value) {
        return isBlank(value) ? null : LocalDate.parse(value.trim(), DAY_MONTH_YEAR);
    }

    private static boolean isTrue(String value) {
        return value != null
                && (value.trim().equalsIgnoreCase("true") || value.trim().equalsIgnoreCase("on"));
    }

    private static boolean isBlank(String value) {
        return value == null || value.isBlank();
    }

    /** Trims the value, and turns blank into null so empty form fields are stored as NULL. */
    private static String clean(String value) {
        return isBlank(value) ? null : value.trim();
    }

    /** Removes spaces and dashes: "+94 71 234 5678" is stored as "+94712345678". */
    private static String normalisePhone(String value) {
        return isBlank(value) ? null : value.replaceAll("[\\s-]", "");
    }
}
