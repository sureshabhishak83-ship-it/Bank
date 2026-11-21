package com.merchant.onboarding.dto;

import com.merchant.onboarding.entity.BusinessType;
import com.merchant.onboarding.entity.Document;
import com.merchant.onboarding.entity.Merchant;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

/** What the API returns for a merchant (registration, get and update). */
public record MerchantResponse(
        Long merchantId,
        BusinessType businessType,
        String legalName,
        String businessName,
        String businessCategory,
        String facilityType,
        String nicNumber,
        LocalDate dateOfBirth,
        String registrationNumber,
        LocalDate registrationDate,
        Integer numberOfDirectors,
        String director1Name,
        String director1Nic,
        String incorporationNumber,
        String companyFormReference,
        String articlesReference,
        String boardResolutionReference,
        String contactNumber,
        String email,
        String businessAddress,
        String holdingBank,
        String accountHolderName,
        String accountNumber,
        String bankCode,
        String branchCode,
        String branchName,
        String applicationStatus,
        LocalDateTime createdAt,
        List<DocumentInfo> documents
) {

    public record DocumentInfo(
            Long documentId,
            String documentType,
            String fileName,
            String verificationStatus,
            LocalDateTime uploadDate
    ) {
    }

    public static MerchantResponse from(Merchant m, List<Document> docs) {
        List<DocumentInfo> documentInfos = docs.stream()
                .map(d -> new DocumentInfo(d.getDocumentId(), d.getDocumentType(), d.getFileName(),
                        d.getVerificationStatus(), d.getUploadDate()))
                .toList();

        return new MerchantResponse(
                m.getMerchantId(),
                m.getBusinessType(),
                m.getLegalName(),
                m.getBusinessName(),
                m.getBusinessCategory(),
                m.getFacilityType(),
                m.getNicNumber(),
                m.getDateOfBirth(),
                m.getRegistrationNumber(),
                m.getRegistrationDate(),
                m.getNumberOfDirectors(),
                m.getDirector1Name(),
                m.getDirector1Nic(),
                m.getIncorporationNumber(),
                m.getCompanyFormReference(),
                m.getArticlesReference(),
                m.getBoardResolutionReference(),
                m.getContactNumber(),
                m.getEmail(),
                m.getBusinessAddress(),
                m.getHoldingBank(),
                m.getAccountHolderName(),
                m.getAccountNumber(),
                m.getBankCode(),
                m.getBranchCode(),
                m.getBranchName(),
                m.getApplicationStatus(),
                m.getCreatedAt(),
                documentInfos
        );
    }
}
