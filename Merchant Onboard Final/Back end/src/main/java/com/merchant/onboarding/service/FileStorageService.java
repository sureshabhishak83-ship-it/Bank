package com.merchant.onboarding.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

/** Saves uploaded documents into the upload folder (app.upload-dir). */
@Service
public class FileStorageService {

    private static final long MAX_BYTES = 10L * 1024 * 1024;
    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("pdf", "jpg", "jpeg", "png");

    private final Path root;

    public FileStorageService(@Value("${app.upload-dir:uploads}") String uploadDir) {
        this.root = Paths.get(uploadDir).toAbsolutePath().normalize();
        try {
            Files.createDirectories(root);
        } catch (IOException ex) {
            throw new UncheckedIOException("Cannot create upload folder " + root, ex);
        }
    }

    /** Returns a message if the file is not acceptable, or null if it is fine. */
    public String validationError(MultipartFile file) {
        if (!ALLOWED_EXTENSIONS.contains(extensionOf(file.getOriginalFilename()))) {
            return "Only PDF, JPG or PNG files are allowed";
        }
        if (file.getSize() > MAX_BYTES) {
            return "File must be 10 MB or smaller";
        }
        return null;
    }

    /**
     * Saves the file under a generated name (the uploaded name is never used as a path)
     * and returns the full path that is stored in the documents table.
     */
    public String store(MultipartFile file, Long merchantId) {
        String storedName = "merchant-" + merchantId + "-" + UUID.randomUUID()
                + "." + extensionOf(file.getOriginalFilename());
        Path target = root.resolve(storedName);

        try (InputStream in = file.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException ex) {
            throw new UncheckedIOException("Could not save the uploaded file", ex);
        }
        return target.toString();
    }

    private static String extensionOf(String filename) {
        if (filename == null) {
            return "";
        }
        int dot = filename.lastIndexOf('.');
        return dot < 0 ? "" : filename.substring(dot + 1).toLowerCase(Locale.ROOT);
    }
}
