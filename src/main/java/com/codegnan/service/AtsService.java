package com.codegnan.service;

import org.springframework.ai.chat.client.ChatClient;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.Map;

@Service
public class AtsService {
    private final ChatClient chatClient;

    public AtsService(ChatClient.Builder builder) {
        this.chatClient = builder.build();
    }

    public Map<String, Object> analyzeAndEnhance(String resumeText, String jobDescription, String company, String jobTitle) {
        String prompt = """
                You are an expert resume optimizer and ATS analyst.
                Analyze the following resume for the job at %s for the position of %s.
                Job Description: %s
                Resume: %s
                
                Provide the output in JSON format with the following keys:
                - atsScore: integer from 0 to 100
                - breakdown: object with metrics like keywordMatchPercent, skillsCoveragePercent, etc.
                - missingKeywords: array of strings
                - suggestions: array of strings for optimizations
                - enhancedSummary: string for rewritten professional summary
                - enhancedExperience: array of strings for rewritten experience bullet points
                - enhancedSkills: array of strings for skills list
                - enhancedProjects: array of strings for project descriptions
                - fullEnhancedResume: string with the complete enhanced resume text
                
                Ensure rewrites use action verbs, measurable impacts, and incorporate ATS-friendly keywords from the job description.
                """.formatted(company, jobTitle, jobDescription, resumeText);

        String response = chatClient.prompt()
                .system("You are an expert in resume enhancement for ATS compatibility.")
                .user(prompt)
                .call()
                .content();

        // For simplicity, assuming response is JSON string; in real code, parse it to Map
        // Here, we return a map with raw response for demo; adjust to parse JSON
        Map<String, Object> result = new HashMap<>();
        result.put("analysis", response); // Replace with parsed JSON in production
        return result;
    }
}