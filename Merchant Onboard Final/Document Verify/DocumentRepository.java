package com.merchant.onboarding.repository;

import com.merchant.onboarding.entity.Document;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface DocumentRepository extends JpaRepository<Document, Long> {

    List<Document> findByMerchantId(Long merchantId);

    List<Document> findByVerificationStatus(String status);
}
