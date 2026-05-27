package com.chatbot.informatika.engine;

import java.io.InputStream;
import java.util.*;
import java.util.logging.Logger;
import org.json.JSONObject;      
import org.json.JSONArray;

public class MLIntentClassifier {

    private static final Logger logger = Logger.getLogger(MLIntentClassifier.class.getName());

    private List<String> vocabulary;
    private Map<String, Double> idf;
    private Map<String, Map<String, Double>> logLikelihood;
    private Map<String, Double> prior;
    private List<String> intents;
    private Set<String> stopwords;

    private boolean modelLoaded = false;

    public MLIntentClassifier() {
        loadModel();
    }

    private void loadModel() {
        try {

            String vocabJson = loadResource("/com/chatbot/informatika/model_output/vocabulary.json");
            JSONObject vocabObj = new JSONObject(vocabJson);
            JSONArray vocabArray = vocabObj.getJSONArray("vocabulary");
            vocabulary = new ArrayList<>();
            for (int i = 0; i < vocabArray.length(); i++) {
                vocabulary.add(vocabArray.getString(i));
            }
            idf = new HashMap<>();
            JSONObject idfObj = vocabObj.getJSONObject("idf");
            for (String key : idfObj.keySet()) {
                idf.put(key, idfObj.getDouble(key));
            }

            String weightsJson = loadResource("/com/chatbot/informatika/model_output/tfidf_weights.json");
            JSONObject weightsObj = new JSONObject(weightsJson);
            logLikelihood = new HashMap<>();
            JSONObject llObj = weightsObj.getJSONObject("log_likelihood");
            for (String intent : llObj.keySet()) {
                Map<String, Double> wordWeights = new HashMap<>();
                JSONObject intentWords = llObj.getJSONObject(intent);
                for (String word : intentWords.keySet()) {
                    wordWeights.put(word, intentWords.getDouble(word));
                }
                logLikelihood.put(intent, wordWeights);
            }
            prior = new HashMap<>();
            JSONObject priorObj = weightsObj.getJSONObject("prior");
            for (String intent : priorObj.keySet()) {
                prior.put(intent, priorObj.getDouble(intent));
            }

            String infoJson = loadResource("/com/chatbot/informatika/model_output/model_info.json");
            JSONObject infoObj = new JSONObject(infoJson);
            intents = new ArrayList<>();
            JSONArray intentArray = infoObj.getJSONArray("intents");
            for (int i = 0; i < intentArray.length(); i++) {
                intents.add(intentArray.getString(i));
            }
            stopwords = new HashSet<>();
            JSONArray swArray = infoObj.getJSONArray("stopwords");
            for (int i = 0; i < swArray.length(); i++) {
                stopwords.add(swArray.getString(i));
            }

            modelLoaded = true;
            logger.info("✅ ML Model berhasil dimuat. Intents: " + intents);

        } catch (Exception e) {
            logger.warning("⚠️ Gagal memuat ML model: " + e.getMessage() + " → fallback ke rule-based");
            modelLoaded = false;
        }
    }

    private String loadResource(String path) throws Exception {
        InputStream is = getClass().getResourceAsStream(path);
        if (is == null) throw new Exception("Resource tidak ditemukan: " + path);
        return new String(is.readAllBytes());
    }

    private List<String> preprocess(String text) {
        text = text.toLowerCase().replaceAll("[^\\w\\s]", " ");
        String[] tokens = text.split("\\s+");
        List<String> result = new ArrayList<>();
        for (String token : tokens) {
            if (token.length() > 2 && !stopwords.contains(token)) {
                result.add(token);
            }
        }
        return result;
    }

    public IntentResult classify(String userInput) {
        if (!modelLoaded) {
            return new IntentResult("unknown", 0.0, false);
        }

        List<String> tokens = preprocess(userInput);
        if (tokens.isEmpty()) {
            return new IntentResult("unknown", 0.0, true);
        }

        Map<String, Double> scores = new HashMap<>();
        for (String intent : intents) {
            double score = prior.getOrDefault(intent, Math.log(1.0 / intents.size()));
            for (String token : tokens) {
                if (vocabulary.contains(token)) {
                    Map<String, Double> weights = logLikelihood.get(intent);
                    if (weights != null && weights.containsKey(token)) {
                        score += weights.get(token);
                    }
                }
            }
            scores.put(intent, score);
        }

        String bestIntent = Collections.max(scores.entrySet(), Map.Entry.comparingByValue()).getKey();
        double bestScore = scores.get(bestIntent);

        double totalExp = scores.values().stream().mapToDouble(s -> Math.exp(s - bestScore)).sum();
        double confidence = 1.0 / totalExp;

        return new IntentResult(bestIntent, confidence, true);
    }

    public boolean isModelLoaded() { return modelLoaded; }

    public static class IntentResult {
        public final String intent;
        public final double confidence;    
        public final boolean modelUsed;

        public IntentResult(String intent, double confidence, boolean modelUsed) {
            this.intent = intent;
            this.confidence = confidence;
            this.modelUsed = modelUsed;
        }

        public boolean isReliable() {
            return confidence > 0.4;  
        }

        @Override
        public String toString() {
            return String.format("Intent: %s (confidence: %.1f%%)", intent, confidence * 100);
        }
    }
}