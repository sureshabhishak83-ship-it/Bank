package com.merchant.onboarding.dto;

import com.merchant.onboarding.util.Patterns;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * JSON body for PUT /api/merchants/{id}.
 * Only the editable details are here. Business type, NIC and documents
 * are not changed through this API.
 */
public record MerchantUpdateRequest(
        @NotBlank @Size(max = 150) String businessName,
        @NotBlank @Size(max = 100) String businessCategory,
        @NotBlank @Pattern(regexp = Patterns.FACILITY, message = "facilityType must be POS Only, QR Only or IPG Only") String facilityType,
        @NotBlank @Pattern(regexp = Patterns.PHONE, message = "Enter a valid Sri Lankan mobile number") String contactNumber,
        @Email @Size(max = 150) String email,
        @NotBlank @Size(max = 2000) String businessAddress,
        @NotBlank @Size(max = 100) String holdingBank,
        @NotBlank @Size(max = 150) String accountHolderName,
        @NotBlank @Pattern(regexp = Patterns.ACCOUNT_NUMBER, message = "Account number must be 1 to 14 digits") String accountNumber,
        @NotBlank @Size(max = 20) String bankCode,
        @NotBlank @Size(max = 20) String branchCode,
        @Size(max = 100) String branchName
) {
}
