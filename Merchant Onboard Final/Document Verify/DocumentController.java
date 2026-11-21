package com.merchant.onboarding.controller;

import com.merchant.onboarding.entity.Document;
import com.merchant.onboarding.service.DocumentService;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/documents")
@CrossOrigin(origins = "*")   // fine for the competition; lock down in real life
public class DocumentController {

    private final DocumentService service;

    public DocumentController(DocumentService service) { this.service = service; }

    // 1) Upload one document
    @PostMapping(value = "/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public Document upload(@RequestParam Long merchantId,
                           @RequestParam String documentType,
                           @RequestParam("file") MultipartFile file) throws IOException {
        return service.upload(merchantId, documentType, file);
    }

    // 2) All docs of one merchant (bank officer review)
    @GetMapping("/merchant/{merchantId}")
    public List<Document> byMerchant(@PathVariable Long merchantId) {
        return service.getByMerchant(merchantId);
    }

    // 3) Everything still waiting for review
    @GetMapping("/pending")
    public List<Document> pending() { return service.getPending(); }

    // 4) View / download the actual file
    @GetMapping("/{id}/file")
    public ResponseEntity<Resource> file(@PathVariable Long id) throws IOException {
        Document d = service.getById(id);
        Resource res = new UrlResource(service.resolvePath(d).toUri());
        if (!res.exists()) return ResponseEntity.notFound().build();
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(d.getContentType()))
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + d.getFileName() + "\"")
                .body(res);
    }

    // 5) Officer approves / rejects
    @PutMapping("/{id}/status")
    public Document status(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return service.updateStatus(id, body.get("status"), body.get("remarks"));
    }
}
