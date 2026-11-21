package com.merchant.onboarding.util;

import com.merchant.onboarding.entity.BusinessType;

import java.util.List;
import java.util.Map;

/**
 * The documents each business type must upload, in the same order as
 * documentRequirements in script.js. The file input for item i is named businessDocument{i}.
 * If the front end changes this list, change it here too.
 */
public final class BusinessDocuments {

    private static final Map<BusinessType, List<String>> REQUIRED = Map.of(
            BusinessType.INDIVIDUAL, List.of(
                    "NIC copy",
                    "Signed merchant application"),
            BusinessType.SOLE_PROPRIETOR, List.of(
                    "NIC copy",
                    "Business registration certificate",
                    "Signed merchant application"),
            BusinessType.PRIVATE_LIMITED, List.of(
                    "Company certificate of incorporation",
                    "Business registration documents",
                    "Articles of association",
                    "Board resolution",
                    "Director NIC copies",
                    "Form 1 / Form 15"));

    private BusinessDocuments() {
    }

    public static List<String> requiredFor(BusinessType type) {
        return REQUIRED.get(type);
    }

    /** The name of the file input for the document at this index, e.g. businessDocument0. */
    public static String inputName(int index) {
        return "businessDocument" + index;
    }
}
