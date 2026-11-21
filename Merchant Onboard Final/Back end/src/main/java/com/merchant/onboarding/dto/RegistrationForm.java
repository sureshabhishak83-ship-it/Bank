package com.merchant.onboarding.dto;

import lombok.Data;

/**
 * The text fields of the registration form.
 *
 * The names match the "name" attributes that index.html and script.js create.
 * The files are read separately in the controller: bankStatement and
 * businessDocument0, businessDocument1, ... All rules are checked in
 * MerchantService, so the user sees every error at once.
 */
@Data
public class RegistrationForm {

    // Step 1: business details (all types)
    private String businessType;
    private String legalName;
    private String businessName;
    private String businessCategory;
    private String otherCategory;
    private String facilityType;
    private String nicNumber;
    private String contactNo;
    private String registeredAddress;

    // Individual
    private String dateOfBirth;

    // Sole proprietor
    private String registrationNumber;
    private String registrationDate;

    // Private limited
    private String companyRegistration;
    private String companyRegistrationDate;
    private String directorCount;
    private String director1;
    private String director1NIC;
    private String incorporationNumber;
    private String companyForm;
    private String articlesReference;
    private String boardResolution;

    // Step 2: bank details
    private String holdingBank;
    private String otherBankName;
    private String accountName;
    private String accountNo;
    private String bankCode;
    private String branchCode;
    private String branchName;

    // Step 3: the consent checkbox (script.js sends "true")
    private String consent;
}
