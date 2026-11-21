package com.merchant.onboarding.entity;

import jakarta.persistence.*;
import lombok.Data;
import java.time.LocalDateTime;

@Entity
@Table(name = "documents")
@Data
public class Document {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long documentId;

    private Long merchantId;
    private String documentType;      // e.g. nicUpload, signedPaper, bankStatement
    private String fileName;          // original name (for display)
    private String filePath;          // where it lives on disk (UUID name)
    private String contentType;       // application/pdf, image/png ...
    private Long fileSize;            // bytes

    private String verificationStatus = "PENDING";  // PENDING / APPROVED / REJECTED
    private String officerRemarks;

    private LocalDateTime uploadedAt = LocalDateTime.now();
}
