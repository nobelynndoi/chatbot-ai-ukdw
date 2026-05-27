package com.chatbot.informatika.engine;

import com.chatbot.informatika.model.MahasiswaFrame;

import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class FactExtractor {

    private static final Map<String, String> ALIAS_MAP = new LinkedHashMap<>();

    private static final Map<String, List<String>> TOPIC_KEYWORDS = new LinkedHashMap<>();

    static {

        ALIAS_MAP.put("persentase_kehadiran", "persentase_kehadiran");
        ALIAS_MAP.put("persen_hadir", "persentase_kehadiran");
        ALIAS_MAP.put("kehadiran", "persentase_kehadiran");
        ALIAS_MAP.put("absensi", "persentase_kehadiran");
        ALIAS_MAP.put("hadir", "persentase_kehadiran");

        ALIAS_MAP.put("sks_lulus", "sks_lulus");
        ALIAS_MAP.put("total_sks", "sks_lulus");
        ALIAS_MAP.put("sks", "sks_lulus");
        ALIAS_MAP.put("kredit", "sks_lulus");

        ALIAS_MAP.put("program_studi", "program_studi");
        ALIAS_MAP.put("prodi", "program_studi");
        ALIAS_MAP.put("jurusan", "program_studi");

        ALIAS_MAP.put("status_aktif", "status_aktif");
        ALIAS_MAP.put("status", "status_aktif");

        ALIAS_MAP.put("nama", "nama");
        ALIAS_MAP.put("nim", "nim");
        ALIAS_MAP.put("semester", "semester");
        ALIAS_MAP.put("sem", "semester");
        ALIAS_MAP.put("ipk", "ipk");

        ALIAS_MAP.put("status_beasiswa", "status_beasiswa");
        ALIAS_MAP.put("beasiswa", "status_beasiswa");

        ALIAS_MAP.put("jumlah_mk_mengulang", "jumlah_mk_mengulang");
        ALIAS_MAP.put("mk_mengulang", "jumlah_mk_mengulang");
        ALIAS_MAP.put("mengulang", "jumlah_mk_mengulang");
        ALIAS_MAP.put("jenis_kelamin", "jenis_kelamin");
        ALIAS_MAP.put("gender", "jenis_kelamin");

        TOPIC_KEYWORDS.put("cumlaude", Arrays.asList(
            "cumlaude", "cumplaude", "cum laude", "pujian", "magna", "summa",
            "lulus terbaik", "predikat", "wisuda terbaik"
        ));
        TOPIC_KEYWORDS.put("skripsi", Arrays.asList(
            "skripsi", "tugas akhir", "ta ", "sidang", "bimbingan",
            "judul skripsi", "proposal", "pembimbing"
        ));
        TOPIC_KEYWORDS.put("kehadiran", Arrays.asList(
            "kehadiran", "hadir", "absen", "bolos", "alpha",
            "tidak masuk", "uas", "absensi", "izin"
        ));
        TOPIC_KEYWORDS.put("beasiswa", Arrays.asList(
            "beasiswa", "bantuan", "biaya kuliah", "gratis",
            "prestasi", "bidikmisi", "kip"
        ));
        TOPIC_KEYWORDS.put("sks", Arrays.asList(
            "sks", "kredit", "beban studi", "maksimum sks",
            "berapa sks", "ambil sks", "batas sks"
        ));
        TOPIC_KEYWORDS.put("ipk", Arrays.asList(
            "ipk", "indeks prestasi", "nilai", "akademik",
            "pengawasan", "bahaya", "rendah", "drop out", "do"
        ));
        TOPIC_KEYWORDS.put("status", Arrays.asList(
            "drop out", "dikeluarkan", "keluar", "masa studi",
            "batas semester", "cuti", "aktif", "tidak aktif"
        ));
        TOPIC_KEYWORDS.put("matkul", Arrays.asList(
            "matkul", "mata kuliah", "matakuliah", "kurikulum", "daftar mata kuliah", "daftar matkul", "daftar matakuliah", "pelajaran"
        ));
    }

    public static class ExtractionResult {
        private final Map<String, String> facts;
        private final Set<String> detectedTopics;
        private final boolean hasStructuredData;
        private final boolean isQuestion;
        private final String originalInput;

        public ExtractionResult(Map<String, String> facts, Set<String> topics,
                                boolean hasStructuredData, boolean isQuestion,
                                String originalInput) {
            this.facts = facts;
            this.detectedTopics = new HashSet<>(topics); 
            this.hasStructuredData = hasStructuredData;
            this.isQuestion = isQuestion;
            this.originalInput = originalInput;
        }

        public Map<String, String> getFacts() { return facts; }
        public Set<String> getDetectedTopics() { return detectedTopics; }
        public boolean hasStructuredData() { return hasStructuredData; }
        public boolean isQuestion() { return isQuestion; }
        public String getOriginalInput() { return originalInput; }
        public boolean hasFacts() { return !facts.isEmpty(); }
        public boolean hasTopics() { return !detectedTopics.isEmpty(); }
    }

    public ExtractionResult analyzeInput(String input) {
        if (input == null || input.trim().isEmpty()) {
            return new ExtractionResult(
                new HashMap<>(), new HashSet<>(), false, false, ""
            );
        }

        String trimmed = input.trim();
        String lower = trimmed.toLowerCase();

        Map<String, String> facts = new HashMap<>();
        Set<String> topics = new HashSet<>();
        boolean hasStructured = false;

        boolean isQuestion = detectQuestion(lower);

        Map<String, String> structuredFacts = parseStructuredInput(trimmed);
        if (!structuredFacts.isEmpty()) {
            facts.putAll(structuredFacts);
            hasStructured = true;
        }

        Map<String, String> naturalFacts = parseNaturalFacts(lower);
        for (Map.Entry<String, String> entry : naturalFacts.entrySet()) {
            facts.putIfAbsent(entry.getKey(), entry.getValue());
        }

        topics = detectTopics(lower);

        return new ExtractionResult(facts, topics, hasStructured, isQuestion, trimmed);
    }

    public MahasiswaFrame extractFacts(String input) {
        MahasiswaFrame frame = new MahasiswaFrame();
        ExtractionResult result = analyzeInput(input);

        for (Map.Entry<String, String> entry : result.getFacts().entrySet()) {
            String key = entry.getKey();
            String value = entry.getValue();

            if ("nama".equals(key)) frame.setNama(value);
            else if ("nim".equals(key)) frame.setNim(value);
            frame.setFact(key, value);
        }

        return frame;
    }

    public void mergeFactsInto(MahasiswaFrame existing, String input) {
        ExtractionResult result = analyzeInput(input);

        for (Map.Entry<String, String> entry : result.getFacts().entrySet()) {
            existing.setFact(entry.getKey(), entry.getValue());
            if ("nama".equals(entry.getKey())) existing.setNama(entry.getValue());
            else if ("nim".equals(entry.getKey())) existing.setNim(entry.getValue());
        }
    }

    private Map<String, String> parseStructuredInput(String input) {
        Map<String, String> facts = new HashMap<>();

        Pattern kvPattern = Pattern.compile(
            "([a-zA-Z_]+)\\s*[:=]\\s*([^,;\\n]+)",
            Pattern.CASE_INSENSITIVE
        );
        Matcher kvMatcher = kvPattern.matcher(input);
        while (kvMatcher.find()) {
            String key = kvMatcher.group(1).trim().toLowerCase();
            String value = kvMatcher.group(2).trim();

            if (value.endsWith("%")) {
                value = value.substring(0, value.length() - 1).trim();
            }

            String standardKey = ALIAS_MAP.getOrDefault(key, key);
            facts.put(standardKey, value);
        }

        return facts;
    }

    private Map<String, String> parseNaturalFacts(String input) {
        Map<String, String> facts = new HashMap<>();

        String cleaned = input.replaceAll("[?!]", " ").trim();

        for (Map.Entry<String, String> alias : ALIAS_MAP.entrySet()) {
            String keyword = alias.getKey();
            String standardName = alias.getValue();

            if (facts.containsKey(standardName)) continue;

            Pattern keywordPattern = Pattern.compile(
                "(?:^|\\s)" + Pattern.quote(keyword) + "(?:\\s|$)",
                Pattern.CASE_INSENSITIVE
            );
            Matcher keywordMatcher = keywordPattern.matcher(cleaned);

            if (keywordMatcher.find()) {
                int keywordStart = keywordMatcher.start();
                int keywordEnd = keywordMatcher.end();

                String after = cleaned.substring(keywordEnd).trim();
                after = after.replaceFirst(
                    "^(saya|nya|adalah|itu|saat ini|sekarang|sudah|udah|itu|ialah|yaitu|sebesar|sekitar)\\s+", ""
                );

                Matcher numberAfter = Pattern.compile("^(\\d+\\.?\\d*)").matcher(after);
                if (numberAfter.find()) {
                    String value = numberAfter.group(1);

                    facts.put(standardName, value);
                    continue;
                }

                String before = cleaned.substring(0, keywordStart).trim();
                Matcher numberBefore = Pattern.compile("(\\d+\\.?\\d*)\\s*$").matcher(before);
                if (numberBefore.find()) {
                    facts.put(standardName, numberBefore.group(1));
                    continue;
                }

                if (standardName.equals("program_studi") || standardName.equals("nama") ||
                    standardName.equals("status_aktif") || standardName.equals("status_beasiswa")) {
                    String[] tokens = after.split("[,;\\s]+");
                    if (tokens.length > 0 && !tokens[0].isEmpty()) {
                        facts.put(standardName, tokens[0]);
                    }
                }
            }
        }

        return facts;
    }

    public Set<String> detectTopics(String input) {
        Set<String> topics = new HashSet<>();
        if (input == null || input.trim().isEmpty()) {
            return topics;
        }
        String lower = input.toLowerCase().trim();

        String[] words = lower.split("[\\s,\\.\\?\\!\\:\\;]+");

        for (Map.Entry<String, List<String>> entry : TOPIC_KEYWORDS.entrySet()) {
            String topic = entry.getKey();
            List<String> keywords = entry.getValue();

            boolean matched = false;

            for (String keyword : keywords) {
                String kwLower = keyword.trim().toLowerCase();

                if (kwLower.contains(" ")) {

                    if (lower.contains(kwLower)) {
                        topics.add(topic);
                        matched = true;
                        break;
                    }
                } else {

                    for (String word : words) {
                        if (word.equals(kwLower)) {
                            topics.add(topic);
                            matched = true;
                            break;
                        }
                    }
                    if (matched) break;
                }
            }

            if (!matched) {
                for (String keyword : keywords) {
                    String kwLower = keyword.trim().toLowerCase();

                    if (kwLower.length() <= 3) {
                        continue;
                    }

                    if (kwLower.contains(" ")) {
                        if (FuzzyMatcher.isFuzzyMatch(lower, kwLower, 2)) {
                            topics.add(topic);
                            matched = true;
                            break;
                        }
                    } else {

                        for (String word : words) {
                            if (word.length() < 3) continue;

                            int threshold = kwLower.length() <= 5 ? 1 : 2;

                            int dist = FuzzyMatcher.getLevenshteinDistance(word, kwLower);
                            if (dist <= threshold) {
                                topics.add(topic);
                                matched = true;
                                break;
                            }
                        }
                        if (matched) break;
                    }
                }
            }
        }

        return topics;
    }

    private boolean detectQuestion(String input) {
        return input.contains("?") ||
               input.startsWith("apakah") ||
               input.startsWith("apa ") ||
               input.startsWith("bagaimana") ||
               input.startsWith("gimana") ||
               input.startsWith("berapa") ||
               input.startsWith("boleh") ||
               input.startsWith("bisa") ||
               input.startsWith("kapan") ||
               input.startsWith("siapa") ||
               input.startsWith("dimana") ||
               input.startsWith("kenapa") ||
               input.startsWith("mengapa") ||
               input.contains("ga?") ||
               input.contains("gak?") ||
               input.contains("nggak") ||
               input.contains("tidak?") ||
               input.contains("kah ") ||
               input.contains("syarat");
    }

    public boolean isCommand(String input) {
        if (input == null) return false;
        String lower = input.trim().toLowerCase();
        return lower.equals("help") ||
               lower.equals("bantuan") ||
               lower.equals("tolong") ||
               lower.equals("analisis") ||
               lower.equals("cek") ||
               lower.equals("check") ||
               lower.equals("analyze") ||
               lower.equals("reset") ||
               lower.equals("clear") ||
               lower.equals("hapus") ||
               lower.equals("statistik") ||
               lower.equals("stats") ||
               lower.equals("info");
    }

    public boolean containsData(String input) {
        if (input == null || input.trim().isEmpty()) return false;
        Pattern kvPattern = Pattern.compile("[a-zA-Z_]+\\s*[:=]\\s*\\S+", Pattern.CASE_INSENSITIVE);
        return kvPattern.matcher(input).find();
    }
}
