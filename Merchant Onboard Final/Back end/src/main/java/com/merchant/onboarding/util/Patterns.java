package com.merchant.onboarding.util;

/** Validation rules shared by the registration form and the update API. */
public final class Patterns {

    /** Old NIC: 9 digits + V or X (912345678V). New NIC: 12 digits (199012345678). */
    public static final String NIC = "^([0-9]{9}[VvXx]|[0-9]{12})$";

    /** Sri Lankan mobile: 07X XXX XXXX or +94 7X XXX XXXX (spaces optional). */
    public static final String PHONE = "^(\\+94\\s?|0)7\\d(\\s?\\d){7}$";

    /** Values of the facility type drop-down on the form. */
    public static final String FACILITY = "POS Only|QR Only|IPG Only";

    /** Account number: 1 to 14 digits. */
    public static final String ACCOUNT_NUMBER = "^[0-9]{1,14}$";

    private Patterns() {
    }
}
