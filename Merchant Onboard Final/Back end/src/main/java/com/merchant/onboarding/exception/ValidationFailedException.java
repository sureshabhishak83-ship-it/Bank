package com.merchant.onboarding.exception;

import java.util.LinkedHashMap;
import java.util.Map;

/** Thrown by the service when business rules fail (for example, a private limited company with no directors). */
public class ValidationFailedException extends RuntimeException {

    private final Map<String, String> errors;

    public ValidationFailedException(Map<String, String> errors) {
        super("Validation failed");
        this.errors = new LinkedHashMap<>(errors);
    }

    public Map<String, String> getErrors() {
        return errors;
    }
}
