package com.merchant.onboarding.exception;

import com.merchant.onboarding.dto.ApiError;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.BindException;
import org.springframework.validation.BindingResult;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.multipart.MaxUploadSizeExceededException;

import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

/** Turns every error into the same JSON shape (see ApiError) so the front end can show it. */
@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final String FIX_FIELDS = "Please correct the highlighted fields";

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ApiError> handleNotFound(ResourceNotFoundException ex) {
        return error(HttpStatus.NOT_FOUND, ex.getMessage(), Map.of());
    }

    @ExceptionHandler(ValidationFailedException.class)
    public ResponseEntity<ApiError> handleRuleViolations(ValidationFailedException ex) {
        return error(HttpStatus.BAD_REQUEST, FIX_FIELDS, ex.getErrors());
    }

    /** Registration form (multipart) field errors. */
    @ExceptionHandler(BindException.class)
    public ResponseEntity<ApiError> handleFormErrors(BindException ex) {
        return error(HttpStatus.BAD_REQUEST, FIX_FIELDS, fieldErrors(ex.getBindingResult()));
    }

    /** JSON body field errors (update API). */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiError> handleJsonErrors(MethodArgumentNotValidException ex) {
        return error(HttpStatus.BAD_REQUEST, FIX_FIELDS, fieldErrors(ex.getBindingResult()));
    }

    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public ResponseEntity<ApiError> handleTooLarge(MaxUploadSizeExceededException ex) {
        return error(HttpStatus.PAYLOAD_TOO_LARGE,
                "Files are too large. Each file must be 10 MB or smaller.", Map.of());
    }

    private static Map<String, String> fieldErrors(BindingResult result) {
        Map<String, String> errors = new LinkedHashMap<>();
        for (FieldError fieldError : result.getFieldErrors()) {
            errors.putIfAbsent(fieldError.getField(), fieldError.getDefaultMessage());
        }
        return errors;
    }

    private static ResponseEntity<ApiError> error(HttpStatus status, String message, Map<String, String> errors) {
        return ResponseEntity.status(status)
                .body(new ApiError(LocalDateTime.now(), status.value(), message, errors));
    }
}
