package com.chatbot.informatika.engine;

import com.chatbot.informatika.model.MahasiswaFrame;
import com.chatbot.informatika.model.Premise;
import com.chatbot.informatika.model.Rule;
import com.chatbot.informatika.dao.KnowledgeBaseDAO;

import java.util.*;

public class InferenceEngine {

    private final KnowledgeBaseDAO knowledgeBaseDAO;

    public InferenceEngine() {
        this.knowledgeBaseDAO = new KnowledgeBaseDAO();
    }

    public InferenceEngine(KnowledgeBaseDAO dao) {
        this.knowledgeBaseDAO = dao;
    }

    public List<InferenceResult> forwardChain(MahasiswaFrame mahasiswa) {

        List<Rule> allRules = knowledgeBaseDAO.getAllActiveRules();

        Map<String, String> workingMemory = mahasiswa.getAllFacts();

        Set<String> firedRuleCodes = new HashSet<>();
        List<InferenceResult> results = new ArrayList<>();
        List<String> inferenceTrace = new ArrayList<>(); 

        boolean newFactAdded = true;
        int iteration = 0;
        int maxIterations = 100; 

        inferenceTrace.add("=== MULAI FORWARD CHAINING ===");
        inferenceTrace.add("Fakta awal: " + workingMemory);

        while (newFactAdded && iteration < maxIterations) {
            newFactAdded = false;
            iteration++;
            inferenceTrace.add("\n--- Iterasi " + iteration + " ---");

            for (Rule rule : allRules) {

                if (firedRuleCodes.contains(rule.getRuleCode())) {
                    continue;
                }

                if (rule.getPremises().isEmpty()) {
                    continue;
                }

                EvaluationDetail detail = evaluateAllPremises(rule, workingMemory);

                if (detail.allSatisfied) {

                    firedRuleCodes.add(rule.getRuleCode());

                    InferenceResult result = new InferenceResult(
                        rule.getRuleCode(),
                        rule.getRuleName(),
                        rule.getCategoryName(),
                        rule.getConclusion(),
                        rule.getPriority(),
                        rule.getSourcePage(),
                        detail.matchedPremises
                    );
                    results.add(result);

                    inferenceTrace.add("✅ FIRED: " + rule.getRuleCode() + " - " + rule.getRuleName());
                    inferenceTrace.add("   Konklusi: " + rule.getConclusion());

                    String derivedFacts = extractDerivedFacts(rule.getConclusion());
                    if (derivedFacts != null) {
                        String[] parts = derivedFacts.split("=");
                        if (parts.length == 2) {
                            String key = parts[0].trim().toLowerCase();
                            String val = parts[1].trim();
                            if (!workingMemory.containsKey(key) ||
                                !workingMemory.get(key).equals(val)) {
                                workingMemory.put(key, val);
                                mahasiswa.setFact(key, val);
                                newFactAdded = true;
                                inferenceTrace.add("   → Fakta baru ditambahkan: " + key + " = " + val);
                            }
                        }
                    }
                } else {
                    inferenceTrace.add("❌ SKIP: " + rule.getRuleCode() +
                        " - Premis tidak terpenuhi: " + detail.failedPremise);
                }
            }
        }

        inferenceTrace.add("\n=== SELESAI (" + iteration + " iterasi, " +
            firedRuleCodes.size() + " rules fired) ===");

        results.sort((a, b) -> Integer.compare(b.getPriority(), a.getPriority()));

        for (InferenceResult r : results) {
            r.setInferenceTrace(inferenceTrace);
        }

        return results;
    }

    private EvaluationDetail evaluateAllPremises(Rule rule, Map<String, String> workingMemory) {
        EvaluationDetail detail = new EvaluationDetail();
        detail.allSatisfied = true;
        detail.matchedPremises = new ArrayList<>();

        for (Premise premise : rule.getPremises()) {
            String factName = premise.getFactName().toLowerCase().trim();
            String actualValue = workingMemory.get(factName);

            if (actualValue == null) {

                detail.allSatisfied = false;
                detail.failedPremise = premise.toString() + " (fakta '" + factName + "' tidak tersedia)";
                return detail;
            }

            boolean satisfied = evaluatePremise(actualValue, premise.getOperator(), premise.getFactValue());

            if (!satisfied) {
                detail.allSatisfied = false;
                detail.failedPremise = premise.toString() +
                    " (aktual: " + factName + " = " + actualValue + ")";
                return detail;
            }

            detail.matchedPremises.add(premise.toString() + " ✓ (aktual: " + actualValue + ")");
        }

        return detail;
    }

    private boolean evaluatePremise(String actualValue, String operator, String expectedValue) {

        actualValue = actualValue.trim();
        expectedValue = expectedValue.trim();

        switch (operator.toUpperCase()) {
            case "=":
            case "==":

                if (isNumeric(actualValue) && isNumeric(expectedValue)) {
                    return Double.parseDouble(actualValue) == Double.parseDouble(expectedValue);
                }
                return actualValue.equalsIgnoreCase(expectedValue);

            case "!=":
            case "<>":
                if (isNumeric(actualValue) && isNumeric(expectedValue)) {
                    return Double.parseDouble(actualValue) != Double.parseDouble(expectedValue);
                }
                return !actualValue.equalsIgnoreCase(expectedValue);

            case ">":
                if (isNumeric(actualValue) && isNumeric(expectedValue)) {
                    return Double.parseDouble(actualValue) > Double.parseDouble(expectedValue);
                }
                return actualValue.compareTo(expectedValue) > 0;

            case "<":
                if (isNumeric(actualValue) && isNumeric(expectedValue)) {
                    return Double.parseDouble(actualValue) < Double.parseDouble(expectedValue);
                }
                return actualValue.compareTo(expectedValue) < 0;

            case ">=":
                if (isNumeric(actualValue) && isNumeric(expectedValue)) {
                    return Double.parseDouble(actualValue) >= Double.parseDouble(expectedValue);
                }
                return actualValue.compareTo(expectedValue) >= 0;

            case "<=":
                if (isNumeric(actualValue) && isNumeric(expectedValue)) {
                    return Double.parseDouble(actualValue) <= Double.parseDouble(expectedValue);
                }
                return actualValue.compareTo(expectedValue) <= 0;

            case "CONTAINS":
                return actualValue.toLowerCase().contains(expectedValue.toLowerCase());

            default:
                System.err.println("[Engine] Operator tidak dikenal: " + operator);
                return false;
        }
    }

    private boolean isNumeric(String str) {
        if (str == null || str.isEmpty()) return false;
        try {
            Double.parseDouble(str);
            return true;
        } catch (NumberFormatException e) {
            return false;
        }
    }

    private String extractDerivedFacts(String conclusion) {
        int start = conclusion.indexOf("[FACT:");
        if (start == -1) return null;
        int end = conclusion.indexOf("]", start);
        if (end == -1) return null;
        return conclusion.substring(start + 6, end);
    }

    private static class EvaluationDetail {
        boolean allSatisfied;
        String failedPremise;
        List<String> matchedPremises;
    }

    public static class InferenceResult {
        private final String ruleCode;
        private final String ruleName;
        private final String categoryName;
        private final String conclusion;
        private final int priority;
        private final String sourcePage;
        private final List<String> matchedPremises;
        private List<String> inferenceTrace;

        public InferenceResult(String ruleCode, String ruleName, String categoryName,
                               String conclusion, int priority, String sourcePage,
                               List<String> matchedPremises) {
            this.ruleCode = ruleCode;
            this.ruleName = ruleName;
            this.categoryName = categoryName;
            this.conclusion = conclusion;
            this.priority = priority;
            this.sourcePage = sourcePage;
            this.matchedPremises = matchedPremises;
        }

        public String getRuleCode() { return ruleCode; }
        public String getRuleName() { return ruleName; }
        public String getCategoryName() { return categoryName; }
        public String getConclusion() { return conclusion; }
        public int getPriority() { return priority; }
        public String getSourcePage() { return sourcePage; }
        public List<String> getMatchedPremises() { return matchedPremises; }
        public List<String> getInferenceTrace() { return inferenceTrace; }

        public void setInferenceTrace(List<String> trace) {
            this.inferenceTrace = trace;
        }

        @Override
        public String toString() {
            return "[" + ruleCode + "] " + conclusion;
        }
    }
}
