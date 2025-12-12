package com.codegnan.service;

import org.apache.pdfbox.Loader;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.text.PDFTextStripper;
import org.apache.poi.xwpf.usermodel.XWPFDocument;
import org.apache.poi.xwpf.extractor.XWPFWordExtractor;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.io.InputStream;

@Service
public class ResumeExtractor {

    public String extractText(MultipartFile file) throws Exception {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("File is empty or null");
        }

        String fileName = file.getOriginalFilename();
        if (fileName == null) {
            throw new IllegalArgumentException("File name is missing");
        }
        fileName = fileName.toLowerCase();

        // IMPORTANT: Convert MultipartFile → byte[] → fresh InputStream
        // This prevents "stream closed" or "already read" errors
        byte[] bytes = file.getBytes();

        if (fileName.endsWith(".pdf")) {
            return extractFromPdf(bytes);
        } else if (fileName.endsWith(".docx") || fileName.endsWith(".doc")) {
            return extractFromDocx(bytes);
        } else {
            throw new IllegalArgumentException("Only PDF and DOCX files are supported. Received: " + fileName);
        }
    }

    private String extractFromPdf(byte[] bytes) throws Exception {
        try (PDDocument document = Loader.loadPDF(bytes)) {  // Modern PDFBox 3.x way (recommended)
            if (document.isEncrypted()) {
                throw new IllegalArgumentException("Encrypted PDF detected");
            }
            PDFTextStripper stripper = new PDFTextStripper();
            String text = stripper.getText(document);
            return text != null ? text.trim() : "";
        }
    }

    private String extractFromDocx(byte[] bytes) throws Exception {
        try (InputStream is = new ByteArrayInputStream(bytes);
             XWPFDocument document = new XWPFDocument(is);
             XWPFWordExtractor extractor = new XWPFWordExtractor(document)) {
             
            String text = extractor.getText();
            return text != null ? text.trim() : "";
        }
    }
}