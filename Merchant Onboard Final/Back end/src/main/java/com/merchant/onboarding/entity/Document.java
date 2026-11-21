package com.merchant.onboarding.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * One row in the "documents" table: an uploaded NIC, business certificate,
 * merchant signature or bank statement.
 * Originally written by Amitha; upload_date and column mappings added by Gajan
 * so it matches sql/01_create_tables.sql.
 */
@Entity
@Table(name = "documents")
@Data
@NoArgsConstructor
public class Document {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "document_id")
    private Long documentId;

    @Column(name = "merchant_id", nullable = false)
    private Long merchantId;

    @Column(name = "document_type", length = 100)
    private String documentType;

    @Column(name = "file_name", length = 255)
    private String fileName;

    @Column(name = "file_path", length = 500)
    private String filePath;

    @Column(name = "upload_date", updatable = false)
    private LocalDateTime uploadDate;

    @Column(name = "verification_status", length = 50)
    private String verificationStatus = "PENDING";

    public Document(Long merchantId, String documentType, String fileName, String filePath) {
        this.merchantId = merchantId;
        this.documentType = documentType;
        this.fileName = fileName;
        this.filePath = filePath;
    }

    @PrePersist
    void onCreate() {
        if (uploadDate == null) {
            uploadDate = LocalDateTime.now();
        }
    }
}
