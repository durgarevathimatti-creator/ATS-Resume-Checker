package com.codegnan.service;

import com.lowagie.text.Document;
import com.lowagie.text.Paragraph;
import com.lowagie.text.pdf.PdfWriter;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;

@Service
public class PdfGenerator {
    public byte[] generatePdf(String text) throws Exception {
        ByteArrayOutputStream os = new ByteArrayOutputStream();
        Document document = new Document();
        PdfWriter.getInstance(document, os);
        document.open();
        document.add(new Paragraph(text));
        document.close();
        return os.toByteArray();
    }
}