package com.merchant.onboarding.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.merchant.onboarding.entity.BusinessType;
import com.merchant.onboarding.util.BusinessDocuments;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.request.MockMultipartHttpServletRequestBuilder;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Tests the three business types (individual, sole proprietor, private limited)
 * with the same field names and files that script.js sends, plus retrieve and update.
 * Runs against H2, so MySQL is not needed.
 */
@SpringBootTest
@AutoConfigureMockMvc
class MerchantControllerTest {

    private static final String UPDATE_JSON = """
            {
              "businessName": "Kamal Stores (Pvt)",
              "businessCategory": "Retail shop",
              "facilityType": "QR Only",
              "contactNumber": "%s",
              "email": "kamal@kamalstores.lk",
              "businessAddress": "No 12, Main Street, Kandy",
              "holdingBank": "Bank of Ceylon (BOC)",
              "accountHolderName": "Kamal Perera",
              "accountNumber": "123456789012",
              "bankCode": "7010",
              "branchCode": "001",
              "branchName": "Kandy"
            }
            """;

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    // ---------- Registration: the three business types ----------

    @Test
    void individualApplicationIsRegistered() throws Exception {
        mockMvc.perform(registration("individual", Map.of(), Set.of()))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.merchantId").isNumber())
                .andExpect(jsonPath("$.businessType").value("INDIVIDUAL"))
                .andExpect(jsonPath("$.dateOfBirth").value("1985-03-15"))
                .andExpect(jsonPath("$.applicationStatus").value("PENDING"))
                .andExpect(jsonPath("$.contactNumber").value("+94712345678"))
                .andExpect(jsonPath("$.documents", hasSize(3)));   // 2 required + bank statement
    }

    @Test
    void soleProprietorApplicationIsRegistered() throws Exception {
        mockMvc.perform(registration("sole", Map.of(), Set.of()))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.businessType").value("SOLE_PROPRIETOR"))
                .andExpect(jsonPath("$.registrationNumber").value("BR-2020-1234"))
                .andExpect(jsonPath("$.registrationDate").value("2020-05-10"))
                .andExpect(jsonPath("$.documents", hasSize(4)));  // 3 required + bank statement
    }

    @Test
    void privateLimitedApplicationIsRegistered() throws Exception {
        mockMvc.perform(registration("private", Map.of(), Set.of()))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.businessType").value("PRIVATE_LIMITED"))
                .andExpect(jsonPath("$.registrationNumber").value("PV-00123"))
                .andExpect(jsonPath("$.numberOfDirectors").value(3))
                .andExpect(jsonPath("$.director1Name").value("Nimal Silva"))
                .andExpect(jsonPath("$.director1Nic").value("751234567V"))
                .andExpect(jsonPath("$.documents", hasSize(7)));  // 6 required + bank statement
    }

    // ---------- Registration: rules that must fail ----------

    @Test
    void privateLimitedWithoutDirectorsIsRejected() throws Exception {
        mockMvc.perform(registration("private", Map.of("directorCount", ""), Set.of()))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.directorCount").exists());
    }

    @Test
    void soleProprietorWithoutRequiredDocumentIsRejected() throws Exception {
        mockMvc.perform(registration("sole", Map.of(), Set.of("businessDocument1")))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.businessDocument1").exists());
    }

    @Test
    void missingBankStatementIsRejected() throws Exception {
        mockMvc.perform(registration("individual", Map.of(), Set.of("bankStatement")))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.bankStatement").exists());
    }

    @Test
    void invalidNicIsRejected() throws Exception {
        mockMvc.perform(registration("individual", Map.of("nicNumber", "12345"), Set.of()))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.nicNumber").exists());
    }

    @Test
    void invalidPhoneNumberIsRejected() throws Exception {
        mockMvc.perform(registration("individual", Map.of("contactNo", "123"), Set.of()))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.contactNo").exists());
    }

    @Test
    void futureRegistrationDateIsRejected() throws Exception {
        mockMvc.perform(registration("sole", Map.of("registrationDate", "01/01/2999"), Set.of()))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.registrationDate").exists());
    }

    @Test
    void missingConsentIsRejected() throws Exception {
        mockMvc.perform(registration("individual", Map.of("consent", ""), Set.of()))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.consent").exists());
    }

    // ---------- Retrieve and update ----------

    @Test
    void merchantDetailsCanBeRetrieved() throws Exception {
        long id = registerAndGetId("individual", Map.of());

        mockMvc.perform(get("/api/merchants/" + id))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.merchantId").value(id))
                .andExpect(jsonPath("$.legalName").value("Kamal Perera"));
    }

    @Test
    void unknownMerchantReturnsNotFound() throws Exception {
        mockMvc.perform(get("/api/merchants/999999"))
                .andExpect(status().isNotFound());
    }

    @Test
    void merchantDetailsCanBeUpdated() throws Exception {
        long id = registerAndGetId("sole", Map.of());

        mockMvc.perform(put("/api/merchants/" + id)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(UPDATE_JSON.formatted("0712345678")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.businessName").value("Kamal Stores (Pvt)"))
                .andExpect(jsonPath("$.facilityType").value("QR Only"))
                .andExpect(jsonPath("$.contactNumber").value("0712345678"));
    }

    @Test
    void invalidUpdateIsRejected() throws Exception {
        long id = registerAndGetId("individual", Map.of());

        mockMvc.perform(put("/api/merchants/" + id)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(UPDATE_JSON.formatted("12345")))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.contactNumber").exists());
    }

    // ---------- Helpers ----------

    private long registerAndGetId(String businessType, Map<String, String> extra) throws Exception {
        MvcResult result = mockMvc.perform(registration(businessType, extra, Set.of()))
                .andExpect(status().isCreated())
                .andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).get("merchantId").asLong();
    }

    /**
     * Builds a registration request the way script.js sends it: the text fields plus one
     * file per input (businessDocument0, businessDocument1, ... and bankStatement).
     * Values in extra replace the defaults. Names in omittedFiles are not sent.
     */
    private MockHttpServletRequestBuilder registration(String businessType,
                                                       Map<String, String> extra,
                                                       Set<String> omittedFiles) {
        MockMultipartHttpServletRequestBuilder request = multipart("/api/merchants");

        int documentCount = BusinessDocuments.requiredFor(BusinessType.ofFormValue(businessType)).size();
        for (int i = 0; i < documentCount; i++) {
            String field = BusinessDocuments.inputName(i);
            if (!omittedFiles.contains(field)) {
                request.file(pdf(field));
            }
        }
        if (!omittedFiles.contains("bankStatement")) {
            request.file(pdf("bankStatement"));
        }

        Map<String, String> params = new LinkedHashMap<>();
        params.put("businessType", businessType);
        params.put("legalName", "Kamal Perera");
        params.put("businessName", "Kamal Stores");
        params.put("businessCategory", "Retail shop");
        params.put("facilityType", "POS Only");
        params.put("nicNumber", "912345678V");
        params.put("contactNo", "+94 71 234 5678");
        params.put("registeredAddress", "No 12, Main Street, Kandy");
        params.put("holdingBank", "Bank of Ceylon (BOC)");
        params.put("accountName", "Kamal Perera");
        params.put("accountNo", "123456789012");
        params.put("bankCode", "7010");
        params.put("branchCode", "001");
        params.put("consent", "true");
        params.putAll(typeSpecificDefaults(businessType));
        params.putAll(extra);

        for (Map.Entry<String, String> entry : params.entrySet()) {
            request.param(entry.getKey(), entry.getValue());
        }
        return request;
    }

    /** The company and individual fields that script.js shows for each business type. */
    private static Map<String, String> typeSpecificDefaults(String businessType) {
        switch (businessType) {
            case "individual":
                return Map.of("dateOfBirth", "15/03/1985");
            case "sole":
                return Map.of(
                        "registrationNumber", "BR-2020-1234",
                        "registrationDate", "10/05/2020");
            default:
                return Map.of(
                        "companyRegistration", "PV-00123",
                        "companyRegistrationDate", "15/01/2019",
                        "directorCount", "3",
                        "director1", "Nimal Silva",
                        "director1NIC", "751234567V",
                        "incorporationNumber", "INC-2019-778",
                        "companyForm", "Form 1 - 2019/778",
                        "articlesReference", "ART-2019-45",
                        "boardResolution", "BR-2019-09");
        }
    }

    private static MockMultipartFile pdf(String fieldName) {
        return new MockMultipartFile(fieldName, fieldName + ".pdf", "application/pdf", "test content".getBytes());
    }
}
