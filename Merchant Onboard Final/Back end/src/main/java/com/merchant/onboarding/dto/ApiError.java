package com.merchant.onboarding.dto;

import java.time.LocalDateTime;
import java.util.Map;

/**
 * Error body returned for every failed request, for example:
 * { "status": 400, "message": "...", "errors": { "nicNumber": "NIC must be ..." } }
 */
public record ApiError(
        LocalDateTime timestamp,
        int status,
        String message,
        Map<String, String> errors
) {
}
