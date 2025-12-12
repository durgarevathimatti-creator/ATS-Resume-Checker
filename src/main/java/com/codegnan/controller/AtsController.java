package com.codegnan.controller;

import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.codegnan.service.ResumeExtractor;
import com.codegnan.service.AtsService;
import com.codegnan.service.PdfGenerator;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/analyze")
@CrossOrigin
public class AtsController {
    private final ResumeExtractor extractor;
    private final AtsService atsService;
    private final PdfGenerator pdfGenerator;

    public AtsController(ResumeExtractor extractor, AtsService atsService, PdfGenerator pdfGenerator) {
        this.extractor = extractor;
        this.atsService = atsService;
        this.pdfGenerator = pdfGenerator;
    }

    @PostMapping("/resume")
    public ResponseEntity<Map<String, Object>> analyzeResume(
            @RequestParam("resume") MultipartFile resume,
            @RequestParam("jobDescription") String jobDescription,
            @RequestParam("company") String company,
            @RequestParam("jobTitle") String jobTitle) {
        try {
            String resumeText = extractor.extractText(resume);
            if (resumeText.isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("error", "Resume contains no text data."));
            }
            Map<String, Object> analysis = atsService.analyzeAndEnhance(resumeText, jobDescription, company, jobTitle);
            return ResponseEntity.ok(analysis);
        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                    .body(Map.of("error", "Error: " + e.getMessage()));
        }
    }

    @PostMapping("/export-pdf")
    public ResponseEntity<byte[]> exportPdf(@RequestBody String enhancedResumeText) {
        try {
            byte[] pdfBytes = pdfGenerator.generatePdf(enhancedResumeText);
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_PDF);
            headers.setContentDispositionFormData("attachment", "enhanced_resume.pdf");
            return new ResponseEntity<>(pdfBytes, headers, HttpStatus.OK);
        } catch (Exception e) {
            return ResponseEntity.internalServerError().build();
        }
    }
}