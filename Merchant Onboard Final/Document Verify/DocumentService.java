package com.merchant.onboarding.service;

import com.merchant.onboarding.entity.Document;
import com.merchant.onboarding.repository.DocumentRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.*;
import java.util.*;

@Service
public class DocumentService {

    private static final long MAX_SIZE = 10L * 1024 * 1024; // 10 MB
    private static final Set<String> ALLOWED_EXT = Set.of("pdf", "jpg", "jpeg", "png");
    private static final Set<String> ALLOWED_MIME =
            Set.of("application/pdf", "image/jpeg", "image/png");
    private static final Set<String> STATUSES = Set.of("PENDING", "APPROVED", "REJECTED");

    private final DocumentRepository repo;
    private final Path uploadDir;

    public DocumentService(DocumentRepository repo,
                           @Value("${app.upload-dir:uploads}") String dir) throws IOException {
        this.repo = repo;
        this.uploadDir = Paths.get(dir).toAbsolutePath().normalize();
        Files.createDirectories(uploadDir);
    }

    public Document upload(Long merchantId, String documentType, MultipartFile file) throws IOException {
        validate(file);

        String original = Paths.get(Objects.requireNonNull(file.getOriginalFilename()))
                               .getFileName().toString();
        String ext = original.substring(original.lastIndexOf('.') + 1).toLowerCase();

        // random name -> no overwrites, no path traversal shenanigans
        String storedName = UUID.randomUUID() + "." + ext;
        Files.copy(file.getInputStream(), uploadDir.resolve(storedName),
                   StandardCopyOption.REPLACE_EXISTING);

        Document d = new Document();
        d.setMerchantId(merchantId);
        d.setDocumentType(documentType);
        d.setFileName(original);
        d.setFilePath(storedName);
        d.setContentType(file.getContentType());
        d.setFileSize(file.getSize());
        return repo.save(d);
    }

    private void validate(MultipartFile file) throws IOException {
        if (file == null || file.isEmpty())
            throw new IllegalArgumentException("Please choose a file.");
        if (file.getSize() > MAX_SIZE)
            throw new IllegalArgumentException("File is larger than 10 MB.");

        String name = file.getOriginalFilename();
        if (name == null || !name.contains("."))
            throw new IllegalArgumentException("File has no extension.");
        String ext = name.substring(name.lastIndexOf('.') + 1).toLowerCase();

        if (!ALLOWED_EXT.contains(ext) || !ALLOWED_MIME.contains(file.getContentType()))
            throw new IllegalArgumentException("Only PDF, JPG and PNG files are allowed.");

        // check the real file signature ("magic bytes"), not just the name
        byte[] h = new byte[8];
        try (InputStream in = file.getInputStream()) {
            if (in.read(h) < 4) throw new IllegalArgumentException("File is corrupted.");
        }
        boolean pdf = h[0] == 0x25 && h[1] == 0x50 && h[2] == 0x44 && h[3] == 0x46;          // %PDF
        boolean png = (h[0] & 0xFF) == 0x89 && h[1] == 0x50 && h[2] == 0x4E && h[3] == 0x47;
        boolean jpg = (h[0] & 0xFF) == 0xFF && (h[1] & 0xFF) == 0xD8 && (h[2] & 0xFF) == 0xFF;
        if (!(pdf || png || jpg))
            throw new IllegalArgumentException("File content doesn't match a PDF/JPG/PNG.");
    }

    public List<Document> getByMerchant(Long merchantId) { return repo.findByMerchantId(merchantId); }

    public List<Document> getPending() { return repo.findByVerificationStatus("PENDING"); }

    public Document getById(Long id) {
        return repo.findById(id).orElseThrow(() -> new NoSuchElementException("Document not found."));
    }

    public Path resolvePath(Document d) { return uploadDir.resolve(d.getFilePath()).normalize(); }

    public Document updateStatus(Long id, String status, String remarks) {
        status = status == null ? "" : status.toUpperCase();
        if (!STATUSES.contains(status))
            throw new IllegalArgumentException("Status must be PENDING, APPROVED or REJECTED.");
        Document d = getById(id);
        d.setVerificationStatus(status);
        d.setOfficerRemarks(remarks);
        return repo.save(d);
    }
}
