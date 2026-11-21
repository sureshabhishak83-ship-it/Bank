package com.merchant.onboarding.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * One row in the "merchants" table.
 * Columns from sql/01 are first; columns from sql/02 and sql/03 are at the bottom.
 */
@Entity
@Table(name = "merchants")
@Getter
@Setter
@NoArgsConstructor
public class Merchant {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "merchant_id")
    private Long merchantId;

    @Enumerated(EnumType.STRING)
    @Column(name = "business_type", length = 50)
    private BusinessType businessType;

    @Column(name = "business_name", length = 150)
    private String businessName;

    @Column(name = "legal_name", length = 150)
    private String legalName;

    @Column(name = "business_category", length = 100)
    private String businessCategory;

    @Column(name = "registration_number", length = 100)
    private String registrationNumber;

    @Column(name = "registration_date")
    private LocalDate registrationDate;

    @Column(name = "business_address", length = 2000)
    private String businessAddress;

    @Column(name = "contact_number", length = 20)
    private String contactNumber;

    @Column(name = "email", length = 150)
    private String email;

    @Column(name = "number_of_directors")
    private Integer numberOfDirectors;

    @Column(name = "application_status", length = 50)
    private String applicationStatus = "PENDING";

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    // ---- added by sql/02_add_registration_fields.sql ----

    @Column(name = "nic_number", length = 12)
    private String nicNumber;

    @Column(name = "facility_type", length = 20)
    private String facilityType;

    @Column(name = "holding_bank", length = 100)
    private String holdingBank;

    @Column(name = "account_holder_name", length = 150)
    private String accountHolderName;

    @Column(name = "account_number", length = 14)
    private String accountNumber;

    @Column(name = "bank_code", length = 20)
    private String bankCode;

    @Column(name = "branch_code", length = 20)
    private String branchCode;

    @Column(name = "branch_name", length = 100)
    private String branchName;

    // ---- added by sql/03_add_individual_and_company_fields.sql ----

    @Column(name = "date_of_birth")
    private LocalDate dateOfBirth;

    @Column(name = "director1_name", length = 150)
    private String director1Name;

    @Column(name = "director1_nic", length = 12)
    private String director1Nic;

    @Column(name = "incorporation_number", length = 100)
    private String incorporationNumber;

    @Column(name = "company_form_reference", length = 100)
    private String companyFormReference;

    @Column(name = "articles_reference", length = 100)
    private String articlesReference;

    @Column(name = "board_resolution_reference", length = 100)
    private String boardResolutionReference;

    @PrePersist
    void onCreate() {
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
        if (applicationStatus == null) {
            applicationStatus = "PENDING";
        }
    }
}
