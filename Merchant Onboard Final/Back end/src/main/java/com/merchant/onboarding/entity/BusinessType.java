package com.merchant.onboarding.entity;

/**
 * The three business types on the front-end form.
 * The form sends individual / sole / private; the database stores
 * INDIVIDUAL / SOLE_PROPRIETOR / PRIVATE_LIMITED.
 */
public enum BusinessType {

    INDIVIDUAL("individual"),
    SOLE_PROPRIETOR("sole"),
    PRIVATE_LIMITED("private");

    private final String formValue;

    BusinessType(String formValue) {
        this.formValue = formValue;
    }

    public String getFormValue() {
        return formValue;
    }

    /** Returns the type for a form value, or null if the value is not one of the three. */
    public static BusinessType ofFormValue(String value) {
        for (BusinessType type : values()) {
            if (type.formValue.equals(value)) {
                return type;
            }
        }
        return null;
    }
}
