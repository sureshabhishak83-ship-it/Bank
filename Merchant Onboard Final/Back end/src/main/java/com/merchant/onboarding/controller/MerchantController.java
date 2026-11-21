package com.merchant.onboarding.controller;

import com.merchant.onboarding.dto.MerchantResponse;
import com.merchant.onboarding.dto.MerchantUpdateRequest;
import com.merchant.onboarding.dto.RegistrationForm;
import com.merchant.onboarding.service.MerchantService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartHttpServletRequest;

import java.util.List;

/**
 * REST endpoints for merchants.
 *
 *   POST /api/merchants          register (multipart form + files)   -> 201
 *   GET  /api/merchants          list, optional ?status=PENDING      -> 200
 *   GET  /api/merchants/{id}     one merchant with its documents     -> 200 / 404
 *   PUT  /api/merchants/{id}     update editable details (JSON)      -> 200 / 404
 */
@RestController
@RequestMapping("/api/merchants")
public class MerchantController {

    private final MerchantService merchantService;

    public MerchantController(MerchantService merchantService) {
        this.merchantService = merchantService;
    }

    /** Called by submit-handler code in script.js with the whole form as FormData. */
    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<MerchantResponse> register(@ModelAttribute RegistrationForm form,
                                                     MultipartHttpServletRequest request) {
        MerchantResponse body = merchantService.register(form, request.getFileMap());
        return ResponseEntity.status(HttpStatus.CREATED).body(body);
    }

    @GetMapping
    public List<MerchantResponse> list(@RequestParam(required = false) String status) {
        return merchantService.list(status);
    }

    @GetMapping("/{id}")
    public MerchantResponse getOne(@PathVariable Long id) {
        return merchantService.getById(id);
    }

    @PutMapping(value = "/{id}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public MerchantResponse update(@PathVariable Long id, @Valid @RequestBody MerchantUpdateRequest request) {
        return merchantService.update(id, request);
    }
}
