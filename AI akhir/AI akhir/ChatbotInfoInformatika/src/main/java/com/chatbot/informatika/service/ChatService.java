package com.chatbot.informatika.service;

import com.chatbot.informatika.dao.KnowledgeBaseDAO;
import com.chatbot.informatika.engine.FactExtractor;
import com.chatbot.informatika.engine.FactExtractor.ExtractionResult;
import com.chatbot.informatika.engine.InferenceEngine;
import com.chatbot.informatika.engine.InferenceEngine.InferenceResult;
import com.chatbot.informatika.model.MahasiswaFrame;
import com.chatbot.informatika.model.Premise;
import com.chatbot.informatika.model.Rule;
import com.chatbot.informatika.model.Course;
import com.chatbot.informatika.dao.CourseRepository;
import com.chatbot.informatika.engine.FuzzyMatcher;
import com.chatbot.informatika.engine.MLIntentClassifier;

import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.ArrayList;

public class ChatService {

    public static class ConversationEntry {
        private final String input;
        private final String response;
        private final Set<String> detectedTopics;

        public ConversationEntry(String input, String response, Set<String> detectedTopics) {
            this.input = input;
            this.response = response;
            this.detectedTopics = detectedTopics;
        }

        public String getInput() { return input; }
        public String getResponse() { return response; }
        public Set<String> getDetectedTopics() { return detectedTopics; }
    }

    private final InferenceEngine inferenceEngine;
    private final FactExtractor factExtractor;
    private final KnowledgeBaseDAO knowledgeBaseDAO;
    private final MLIntentClassifier mlClassifier;

    private final List<ConversationEntry> conversationHistory = new ArrayList<>();
    private static final int MAX_HISTORY = 10;

    private MahasiswaFrame currentMahasiswa;
    private String lastAiInfo = ""; 
    private boolean sessionActive;

    private static final Map<String, String> ABBREVIATION_DICT = new java.util.HashMap<>();
    private static final List<Map.Entry<String, String>> SORTED_ABBREV = new ArrayList<>();
    private static final Set<String> COMMON_ACRONYMS = new java.util.HashSet<>(java.util.Arrays.asList(
        "SKS", "IPK", "NIM", "DO", "KRS", "TI", "UKDW", "MK", "MKH", "AI", "RTI", "KKN", "KP", "NLP"
    ));

    static {

        ABBREVIATION_DICT.put("pak", "Pendidikan Agama Kristen");
        ABBREVIATION_DICT.put("bhsind", "Bahasa Indonesia");
        ABBREVIATION_DICT.put("imk", "Interaksi Manusia dan Komputer");
        ABBREVIATION_DICT.put("tekom", "Teknologi Komputer");
        ABBREVIATION_DICT.put("prtekom", "Praktikum Teknologi Komputer");
        ABBREVIATION_DICT.put("matek", "Matematika Teknik");
        ABBREVIATION_DICT.put("logmat", "Logika Matematika");

        ABBREVIATION_DICT.put("pkn", "Pendidikan Kewarganegaraan");
        ABBREVIATION_DICT.put("jarkom", "Jaringan Komputer");
        ABBREVIATION_DICT.put("prjarkom", "Praktikum Jaringan Komputer");
        ABBREVIATION_DICT.put("alpro", "Algoritma dan Pemrograman");
        ABBREVIATION_DICT.put("pralpro", "Praktikum Algoritma dan Pemrograman");
        ABBREVIATION_DICT.put("madis", "Matematika Diskrit");
        ABBREVIATION_DICT.put("arorkom", "Arsitektur dan Organisasi Komputer");
        ABBREVIATION_DICT.put("stat", "Statistik");

        ABBREVIATION_DICT.put("strukdat", "Struktur Data");
        ABBREVIATION_DICT.put("prstrukdat", "Praktikum Struktur Data");
        ABBREVIATION_DICT.put("inlan", "Infrastruktur LAN");
        ABBREVIATION_DICT.put("prinlan", "Praktikum Infrastruktur LAN");
        ABBREVIATION_DICT.put("sbd", "Sistem Basis Data");
        ABBREVIATION_DICT.put("prsbd", "Praktikum Sistem Basis Data");
        ABBREVIATION_DICT.put("ro", "Riset Operasi");
        ABBREVIATION_DICT.put("so", "Sistem Operasi");

        ABBREVIATION_DICT.put("pp", "Pendidikan Pancasila");
        ABBREVIATION_DICT.put("progweb", "Pemrograman Web");
        ABBREVIATION_DICT.put("prprogweb", "Praktikum Pemrograman Web");
        ABBREVIATION_DICT.put("ai", "Kecerdasan Buatan");
        ABBREVIATION_DICT.put("kakom", "Keamanan Komputer");
        ABBREVIATION_DICT.put("etprof", "Etika Profesi Teknologi Informasi");
        ABBREVIATION_DICT.put("rpl-bo", "Rekayasa Perangkat Lunak Berorientasi Objek");
        ABBREVIATION_DICT.put("prrpl-bo", "Praktikum Rekayasa Perangkat Lunak Berorientasi Objek");

        ABBREVIATION_DICT.put("manpro", "Manajemen Proyek Teknologi Informasi");
        ABBREVIATION_DICT.put("rti", "Riset Teknologi Informasi");
        ABBREVIATION_DICT.put("kkn", "Kuliah Kerja Nyata");
        ABBREVIATION_DICT.put("kp", "Kerja Praktik");
        ABBREVIATION_DICT.put("skripsi", "Skripsi");
        ABBREVIATION_DICT.put("mkp", "Mata Kuliah Pilihan");

        SORTED_ABBREV.addAll(ABBREVIATION_DICT.entrySet());
        SORTED_ABBREV.sort((a, b) -> Integer.compare(b.getKey().length(), a.getKey().length()));
    }

    public ChatService() {
        this.inferenceEngine = new InferenceEngine();
        this.factExtractor = new FactExtractor();
        this.knowledgeBaseDAO = new KnowledgeBaseDAO();
        this.mlClassifier = new MLIntentClassifier();
        this.currentMahasiswa = new MahasiswaFrame();
        this.sessionActive = false;
    }

    public String processInput(String userInput) {
        if (userInput == null || userInput.trim().isEmpty()) {
            return "Silakan ketik pertanyaan atau data mahasiswa. Ketik 'bantuan' untuk panduan.";
        }

        String input = userInput.trim();

        Pattern acronymPattern = Pattern.compile("\\b[A-Z]{2,10}\\b");
        Matcher m = acronymPattern.matcher(input);
        while (m.find()) {
            String acronym = m.group();
            String acronymLower = acronym.toLowerCase();
            if (!ABBREVIATION_DICT.containsKey(acronymLower) && !COMMON_ACRONYMS.contains(acronym)) {
                return "Maaf, saya tidak menemukan singkatan tersebut di kurikulum resmi Informatika. Bisa tolong sebutkan nama panjangnya?";
            }
        }

        for (Map.Entry<String, String> entry : SORTED_ABBREV) {
            String regex = "(?i)\\b" + Pattern.quote(entry.getKey()) + "\\b";
            input = input.replaceAll(regex, entry.getValue());
        }

        String inputLower = input.toLowerCase();
        if (inputLower.equals("reset") || inputLower.equals("clear") || inputLower.equals("hapus")) {
            conversationHistory.clear();
            return resetSession();
        }

        String resolvedInput = resolveContextualInput(input);

        String response = processInputInternal(resolvedInput);

        Set<String> topics = factExtractor.detectTopics(resolvedInput);

        if (!factExtractor.isCommand(input)) {
            saveToHistory(input, response, topics);
        }

        return response;
    }

    private String resolveContextualInput(String input) {
        String lower = input.toLowerCase().trim();
        boolean isFollowUp = false;

        if (lower.contains("itu") || lower.contains("tersebut") || lower.contains("tadi") ||
            lower.contains("-nya") || lower.contains(" nya") ||
            lower.contains("syaratnya") || lower.contains("sksnya") ||
            lower.contains("kapan") || lower.contains("bagaimana") ||
            lower.contains("jelaskan lebih") || lower.contains("lebih lanjut") ||
            lower.equals("lanjut") || lower.equals("lanjutkan") ||
            ((lower.contains("berapa") || lower.contains("apa")) && (lower.contains("sks") || lower.contains("syarat")))) {
            isFollowUp = true;
        }

        if (isFollowUp && !conversationHistory.isEmpty()) {

            String lastTopic = null;
            for (int i = conversationHistory.size() - 1; i >= 0; i--) {
                ConversationEntry entry = conversationHistory.get(i);
                if (entry.getDetectedTopics() != null && !entry.getDetectedTopics().isEmpty()) {
                    lastTopic = entry.getDetectedTopics().iterator().next();
                    break;
                }
            }

            if (lastTopic != null) {
                String topicKeyword = "";
                switch (lastTopic) {
                    case "skripsi":
                        topicKeyword = "skripsi";
                        break;
                    case "kkn":
                        topicKeyword = "kkn";
                        break;
                    case "beasiswa":
                        topicKeyword = "beasiswa";
                        break;
                    case "cumlaude":
                        topicKeyword = "cumlaude";
                        break;
                    case "sks":
                        topicKeyword = "sks";
                        break;
                    case "ipk":
                        topicKeyword = "ipk";
                        break;
                    case "status":
                        topicKeyword = "masa studi";
                        break;
                    case "matkul":
                        topicKeyword = "matkul";
                        break;
                    default:
                        topicKeyword = lastTopic;
                }

                if (!lower.contains(topicKeyword)) {
                    return input + " " + topicKeyword;
                }
            }
        }
        return input;
    }

    private void saveToHistory(String input, String response, Set<String> topics) {
        conversationHistory.add(new ConversationEntry(input, response, topics));
        if (conversationHistory.size() > MAX_HISTORY) {
            conversationHistory.remove(0);
        }
    }

    private String processInputInternal(String userInput) {
        String input = userInput.trim();
        String inputLower = input.toLowerCase();

        if (inputLower.equals("bantuan") || inputLower.equals("help") || inputLower.equals("tolong")) {
            return getHelpMessage();
        }
        if (inputLower.equals("statistik") || inputLower.equals("stats") || inputLower.equals("info")) {
            return getStatisticsMessage();
        }
        if (inputLower.equals("profil") || inputLower.equals("data") || inputLower.equals("fakta")) {
            return getCurrentProfile();
        }
        if (inputLower.equals("analisis") || inputLower.equals("cek") ||
            inputLower.equals("check") || inputLower.equals("analyze")) {
            return runAnalysis();
        }

        ExtractionResult extraction = factExtractor.analyzeInput(input);

        MLIntentClassifier.IntentResult mlResult = null;
        String aiInfoTag = "";
        if (mlClassifier.isModelLoaded()) {
            mlResult = mlClassifier.classify(input);
            System.out.println("[AI] ML Prediction: " + mlResult);

            if (mlResult.isReliable()) {

                String mappedTopic = mapIntentToTopic(mlResult.intent);
                if (mappedTopic != null && !extraction.getDetectedTopics().contains(mappedTopic)) {
                    extraction.getDetectedTopics().add(mappedTopic);
                    System.out.println("[AI] Enriched topics with ML intent: " + mappedTopic);
                }
                aiInfoTag = String.format(
                    "🤖 AI Detection: intent=\"%s\" (confidence: %.1f%%) — Naive Bayes + TF-IDF\n",
                    mlResult.intent, mlResult.confidence * 100
                );
            } else {
                aiInfoTag = String.format(
                    "🤖 AI Detection: intent=\"%s\" (confidence: %.1f%% — low) — fallback ke rule-based\n",
                    mlResult.intent, mlResult.confidence * 100
                );
            }
        }

        this.lastAiInfo = aiInfoTag;

        String semesterVal = findTargetSemester(inputLower);
        if (semesterVal == null) semesterVal = extraction.getFacts().get("semester");
        boolean isCourseQuery = extraction.getDetectedTopics().contains("matkul") || 
            (semesterVal != null && (inputLower.contains("matkul") || inputLower.contains("mata kuliah") || inputLower.contains("kurikulum")));

        if (isCourseQuery) {
            String courseAnswer = processCourseQuery(extraction);
            if (courseAnswer != null && !courseAnswer.contains("PENCARIAN MATA KULIAH")) {
                return courseAnswer;
            }
        }

        if (sessionActive && !currentMahasiswa.getAllFacts().isEmpty() && 
            inputLower.contains("berapa")) {
            if (inputLower.contains("sks")) {
                String sks = currentMahasiswa.getFact("sks_lulus");
                if (sks != null) return "📊 Total SKS Anda saat ini adalah " + sks + " SKS.";
            }
            if (inputLower.contains("ipk")) {
                String ipk = currentMahasiswa.getFact("ipk");
                if (ipk != null) return "📊 IPK Anda saat ini adalah " + ipk + ".";
            }
            if (inputLower.contains("semester")) {
                String semester = currentMahasiswa.getFact("semester");
                if (semester != null) return "📊 Anda saat ini berada di semester " + semester + ".";
            }
        }

        boolean isPersonalEvaluation = sessionActive && !currentMahasiswa.getAllFacts().isEmpty() &&
            (inputLower.contains("saya") || inputLower.contains("aku") ||
             (currentMahasiswa.getNama() != null && inputLower.contains(currentMahasiswa.getNama().toLowerCase())) ||
             inputLower.contains("bisa") || inputLower.contains("boleh") ||
             inputLower.contains("sudah") || inputLower.contains("apakah") ||
             inputLower.contains("memenuhi") || inputLower.contains("layak") ||
             inputLower.contains("cukup"));

        if (!isPersonalEvaluation) {
            String academicAnswer = processAcademicQA(inputLower);
            if (academicAnswer != null) {
                return academicAnswer;
            }
        }
        boolean hasFacts = extraction.hasFacts();
        boolean hasTopics = extraction.hasTopics();
        boolean isQuestion = extraction.isQuestion();

        boolean hasActionableTopic = false;
        for (String t : extraction.getDetectedTopics()) {
            if (!t.equals("sks") && !t.equals("ipk") && !t.equals("kehadiran") && !t.equals("status") && !t.equals("matkul")) {
                hasActionableTopic = true;
                break;
            }
        }

        if (hasFacts && (!hasTopics || (!hasActionableTopic && !isQuestion))) {

            return processDataInput(extraction, false);
        } else if (hasFacts && hasTopics) {

            return processSmartQuery(extraction);
        } else if (!hasFacts && hasTopics) {

            if (sessionActive && !currentMahasiswa.getAllFacts().isEmpty()) {

                return processTopicWithExistingData(extraction);
            } else {

                return processTopicInfoQuery(extraction);
            }
        } else {

            List<Rule> textSearchRules = knowledgeBaseDAO.searchRulesByText(input);
            if (!textSearchRules.isEmpty()) {
                StringBuilder sb = new StringBuilder();
                sb.append(aiInfoTag);
                sb.append("📋 Saya menemukan aturan yang mungkin terkait dengan pertanyaan Anda:\n\n");
                for (Rule rule : textSearchRules) {
                    sb.append(formatRuleInfo(rule));
                    sb.append("\n");
                }
                sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");
                sb.append("💡 Anda bisa memasukkan data mahasiswa Anda untuk mengecek apakah syarat-syarat di atas terpenuhi.");
                return sb.toString();
            }

            return aiInfoTag + "🙏 Maaf, informasi yang Anda tanyakan belum tersedia di dalam dokumen panduan akademik Program Studi Informatika UKDW yang saya miliki.\n\n" +
                   "Saya hanya dapat membantu menjawab pertanyaan seputar aturan akademis, kurikulum, syarat kelulusan, skripsi, KKN, Kerja Praktik (KP), beasiswa, dan batasan SKS berdasarkan IPK di Informatika UKDW.\n\n" +
                   "Silakan ajukan pertanyaan lain seputar topik-topik tersebut atau ketik 'bantuan' untuk panduan penggunaan.";
        }
    }

    private String processSmartQuery(ExtractionResult extraction) {

        Map<String, String> newFacts = extraction.getFacts();
        for (Map.Entry<String, String> entry : newFacts.entrySet()) {
            currentMahasiswa.setFact(entry.getKey(), entry.getValue());
            if ("nama".equals(entry.getKey())) currentMahasiswa.setNama(entry.getValue());
            if ("nim".equals(entry.getKey())) currentMahasiswa.setNim(entry.getValue());
        }
        sessionActive = true;

        Set<String> topics = extraction.getDetectedTopics();

        StringBuilder sb = new StringBuilder();
        sb.append(lastAiInfo);
        sb.append("📝 Data yang terdeteksi dari pertanyaan Anda:\n");
        for (Map.Entry<String, String> entry : newFacts.entrySet()) {
            sb.append("   • ").append(entry.getKey()).append(" = ").append(entry.getValue()).append("\n");
        }
        sb.append("\n");

        List<InferenceResult> allResults = inferenceEngine.forwardChain(currentMahasiswa);

        List<InferenceResult> filteredResults = filterByTopics(allResults, topics);

        sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");
        sb.append("🔍 HASIL ANALISIS\n");
        sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n");

        if (filteredResults.isEmpty()) {

            List<Rule> relevantRules = knowledgeBaseDAO.searchRulesByKeywords(topics);
            if (!relevantRules.isEmpty()) {
                sb.append("Berdasarkan data Anda, berikut aturan terkait:\n\n");
                for (Rule rule : relevantRules) {
                    sb.append(formatRuleInfo(rule));
                    sb.append(evaluateAgainstCurrentData(rule));
                    sb.append("\n");
                }
            } else if (!allResults.isEmpty()) {
                sb.append("Tidak ditemukan aturan yang cocok untuk topik spesifik tersebut, ");
                sb.append("tetapi ditemukan ").append(allResults.size()).append(" aturan lain yang cocok:\n\n");
                for (int i = 0; i < allResults.size(); i++) {
                    sb.append(formatInferenceResult(i + 1, allResults.get(i)));
                }
            } else {
                sb.append("ℹ️ Data yang Anda berikan belum cukup untuk dianalisis.\n");
                sb.append("Coba tambahkan data lain seperti semester, IPK, atau SKS.\n");
            }
        } else {
            sb.append("Ditemukan ").append(filteredResults.size()).append(" aturan yang cocok:\n\n");
            for (int i = 0; i < filteredResults.size(); i++) {
                sb.append(formatInferenceResult(i + 1, filteredResults.get(i)));
            }
        }

        sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");
        sb.append("💡 Tips: Tambahkan data lain untuk analisis lebih lengkap.");

        return sb.toString();
    }

    private String processDataInput(ExtractionResult extraction, boolean isExplicitAnalysis) {

        Map<String, String> newFacts = extraction.getFacts();
        for (Map.Entry<String, String> entry : newFacts.entrySet()) {
            currentMahasiswa.setFact(entry.getKey(), entry.getValue());
            if ("nama".equals(entry.getKey())) currentMahasiswa.setNama(entry.getValue());
            if ("nim".equals(entry.getKey())) currentMahasiswa.setNim(entry.getValue());
        }
        sessionActive = true;

        StringBuilder sb = new StringBuilder();
        sb.append(lastAiInfo);
        sb.append("📝 Data berhasil direkam!\n\n");
        sb.append(formatProfile(currentMahasiswa));
        sb.append("\n");

        if (isExplicitAnalysis) {

            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            sb.append("🔍 HASIL ANALISIS FORWARD CHAINING\n");
            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n");

            List<InferenceResult> results = inferenceEngine.forwardChain(currentMahasiswa);

            if (results.isEmpty()) {
                sb.append("ℹ️ Tidak ada aturan yang cocok dengan data Anda saat ini.\n");
                sb.append("Pastikan Anda sudah memasukkan data yang cukup ");
                sb.append("(semester, IPK, SKS, dll).\n");
            } else {
                sb.append("Ditemukan ").append(results.size()).append(" aturan yang cocok:\n\n");
                for (int i = 0; i < results.size(); i++) {
                    sb.append(formatInferenceResult(i + 1, results.get(i)));
                }
            }

            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            sb.append("💡 Tips: Ketik data tambahan atau tanyakan topik spesifik.");
        } else {
            sb.append("💡 Profil Anda telah disimpan di sesi ini.\n");
            sb.append("Sekarang Anda bisa bertanya spesifik terkait profil Anda, misalnya:\n");
            sb.append("   • \"apakah saya bisa ambil skripsi?\"\n");
            sb.append("   • \"apakah saya berpotensi cumlaude?\"\n");
            sb.append("   • \"ketik 'analisis' untuk mengecek otomatis seluruh aturan.\"");
        }

        return sb.toString();
    }

    private String processTopicWithExistingData(ExtractionResult extraction) {
        Set<String> topics = extraction.getDetectedTopics();

        List<InferenceResult> allResults = inferenceEngine.forwardChain(currentMahasiswa);
        List<InferenceResult> filtered = filterByTopics(allResults, topics);

        StringBuilder sb = new StringBuilder();
        sb.append(lastAiInfo);
        sb.append("🔍 Berdasarkan data Anda sebelumnya:\n\n");

        if (!filtered.isEmpty()) {
            for (int i = 0; i < filtered.size(); i++) {
                sb.append(formatInferenceResult(i + 1, filtered.get(i)));
            }
        } else {

            List<Rule> relevantRules = knowledgeBaseDAO.searchRulesByKeywords(topics);
            if (!relevantRules.isEmpty()) {
                sb.append("Berikut aturan terkait pertanyaan Anda:\n\n");
                for (Rule rule : relevantRules) {
                    sb.append(formatRuleInfo(rule));
                    sb.append(evaluateAgainstCurrentData(rule));
                    sb.append("\n");
                }
            } else {
                sb.append("ℹ️ Tidak ditemukan aturan yang terkait dengan topik tersebut.\n");
            }
        }

        return sb.toString();
    }

    private String processTopicInfoQuery(ExtractionResult extraction) {
        Set<String> topics = extraction.getDetectedTopics();
        List<Rule> relevantRules = knowledgeBaseDAO.searchRulesByKeywords(topics);

        StringBuilder sb = new StringBuilder();
        sb.append(lastAiInfo);

        if (relevantRules.isEmpty()) {
            sb.append("ℹ️ Tidak ditemukan aturan terkait topik tersebut.\n");
            sb.append("Coba kata kunci lain atau ketik 'bantuan' untuk panduan.");
            return sb.toString();
        }

        sb.append("📋 Saya menemukan ").append(relevantRules.size())
          .append(" aturan terkait pertanyaan Anda:\n\n");

        for (Rule rule : relevantRules) {
            sb.append(formatRuleInfo(rule));
            sb.append("\n");
        }

        sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");
        sb.append("💡 Masukkan data Anda untuk analisis lebih detail!\n");
        sb.append("Contoh: Semester: 7, IPK: 3.25, SKS: 130");

        return sb.toString();
    }

    private List<InferenceResult> filterByTopics(List<InferenceResult> results, Set<String> topics) {
        if (topics.isEmpty()) return results;

        return results.stream().filter(r -> {
            String ruleName = r.getRuleName().toLowerCase();
            String catName = r.getCategoryName().toLowerCase();
            String conclusion = r.getConclusion().toLowerCase();
            String combined = ruleName + " " + conclusion + " " + catName;

            return topics.stream().anyMatch(t -> {
                String tl = t.toLowerCase();
                if (tl.equals("sks")) {
                    return ruleName.contains("sks") || catName.contains("sks") || catName.contains("kelulusan");
                }
                return combined.contains(tl);
            });
        }).toList();
    }

    private String formatInferenceResult(int index, InferenceResult result) {
        StringBuilder sb = new StringBuilder();
        sb.append("━━━ ").append(index).append(". ")
          .append(result.getRuleName())
          .append(" [").append(result.getRuleCode()).append("] ━━━\n");

        sb.append("📂 Kategori : ").append(result.getCategoryName()).append("\n");

        sb.append("📋 Kondisi  :\n");
        for (String premise : result.getMatchedPremises()) {
            sb.append("   • ").append(premise).append("\n");
        }

        sb.append("💡 Konklusi :\n   ")
          .append(result.getConclusion()).append("\n");

        if (result.getSourcePage() != null && !result.getSourcePage().isEmpty()) {
            sb.append("📖 Sumber   : ").append(result.getSourcePage()).append("\n");
        }

        sb.append("\n");
        return sb.toString();
    }

    private String formatRuleInfo(Rule rule) {
        StringBuilder sb = new StringBuilder();
        sb.append("📌 ").append(rule.getRuleName())
          .append(" [").append(rule.getRuleCode()).append("]\n");
        sb.append("📂 Kategori: ").append(rule.getCategoryName()).append("\n");

        if (!rule.getPremises().isEmpty()) {
            sb.append("📋 Syarat:\n");
            for (Premise p : rule.getPremises()) {
                sb.append("   • ").append(p.getFactName())
                  .append(" ").append(p.getOperator())
                  .append(" ").append(p.getFactValue()).append("\n");
            }
        }

        sb.append("💡 Jika terpenuhi:\n   ").append(rule.getConclusion()).append("\n");

        if (rule.getSourcePage() != null && !rule.getSourcePage().isEmpty()) {
            sb.append("📖 Sumber: ").append(rule.getSourcePage()).append("\n");
        }

        return sb.toString();
    }

    private String evaluateAgainstCurrentData(Rule rule) {
        if (!sessionActive || currentMahasiswa.getAllFacts().isEmpty()) {
            return "";
        }

        StringBuilder sb = new StringBuilder();
        sb.append("📊 Status data Anda:\n");
        boolean allMet = true;

        for (Premise p : rule.getPremises()) {
            String actual = currentMahasiswa.getFact(p.getFactName());
            if (actual != null) {

                boolean met = checkPremise(actual, p.getOperator(), p.getFactValue());
                sb.append("   ").append(met ? "✅" : "❌").append(" ")
                  .append(p.getFactName()).append(" ").append(p.getOperator())
                  .append(" ").append(p.getFactValue())
                  .append(" (Anda: ").append(actual).append(")\n");
                if (!met) allMet = false;
            } else {
                sb.append("   ⚪ ").append(p.getFactName()).append(" ").append(p.getOperator())
                  .append(" ").append(p.getFactValue())
                  .append(" (belum diisi)\n");
                allMet = false;
            }
        }

        if (allMet) {
            sb.append("   → ✅ Semua syarat TERPENUHI!\n");
        }

        return sb.toString();
    }

    private boolean checkPremise(String actual, String operator, String expected) {
        try {
            double a = Double.parseDouble(actual);
            double e = Double.parseDouble(expected);
            return switch (operator) {
                case "=" -> a == e;
                case "!=" -> a != e;
                case ">" -> a > e;
                case "<" -> a < e;
                case ">=" -> a >= e;
                case "<=" -> a <= e;
                default -> actual.equalsIgnoreCase(expected);
            };
        } catch (NumberFormatException ex) {
            return switch (operator) {
                case "=" -> actual.equalsIgnoreCase(expected);
                case "!=" -> !actual.equalsIgnoreCase(expected);
                case "CONTAINS" -> actual.toLowerCase().contains(expected.toLowerCase());
                default -> false;
            };
        }
    }

    private String runAnalysis() {
        if (!sessionActive || currentMahasiswa.getAllFacts().isEmpty()) {
            return "⚠️ Belum ada data mahasiswa yang diinput.\n" +
                   "Silakan masukkan data terlebih dahulu.\n\n" +
                   "Contoh:\nNama: Budi, Semester: 7, IPK: 3.25, SKS: 130";
        }

        ExtractionResult dummy = new ExtractionResult(
            currentMahasiswa.getAllFacts(),
            new java.util.HashSet<>(), true, false, ""
        );
        return processDataInput(dummy, true);
    }

    private String resetSession() {
        currentMahasiswa = new MahasiswaFrame();
        sessionActive = false;
        return "🔄 Sesi direset. Semua data mahasiswa telah dihapus.\n" +
               "Silakan masukkan data mahasiswa baru atau ajukan pertanyaan.";
    }

    private String getCurrentProfile() {
        if (!sessionActive || currentMahasiswa.getAllFacts().isEmpty()) {
            return "ℹ️ Belum ada data mahasiswa yang diinput.";
        }
        return formatProfile(currentMahasiswa);
    }

    private String formatProfile(MahasiswaFrame frame) {
        StringBuilder sb = new StringBuilder();
        sb.append("👤 PROFIL MAHASISWA\n");

        Map<String, String> facts = frame.getAllFacts();

        String[] priorityFields = {"nama", "nim", "semester", "ipk", "sks_lulus",
                                    "persentase_kehadiran", "status_aktif", "program_studi"};
        String[] labels = {"Nama", "NIM", "Semester", "IPK", "SKS Lulus",
                           "Kehadiran (%)", "Status Aktif", "Program Studi"};

        for (int i = 0; i < priorityFields.length; i++) {
            String value = facts.get(priorityFields[i]);
            if (value != null) {
                sb.append("   ").append(labels[i]).append(": ").append(value).append("\n");
            }
        }

        for (Map.Entry<String, String> entry : facts.entrySet()) {
            boolean isPriority = false;
            for (String pf : priorityFields) {
                if (pf.equals(entry.getKey())) {
                    isPriority = true;
                    break;
                }
            }
            if (!isPriority) {
                sb.append("   ").append(entry.getKey()).append(": ").append(entry.getValue()).append("\n");
            }
        }

        return sb.toString();
    }

    private String getHelpMessage() {
        return """
            📖 PANDUAN CHATBOT INFO-INFORMATIKA
            ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

            🔹 CARA 1 — TANYA LANGSUNG (Natural):
               "apakah saya masuk cumlaude ipk 4.0?"
               "ipk saya 1.8 bahaya ga?"
               "semester 7 bisa ambil skripsi?"
               "apa syarat beasiswa?"

            🔹 CARA 2 — FORMAT TERSTRUKTUR:
               Nama: Budi, Semester: 7, IPK: 3.25,
               IPK: 3.25, SKS: 130

            🔹 PERINTAH:
               • bantuan   → Panduan ini
               • analisis  → Jalankan ulang analisis
               • profil    → Lihat data saat ini
               • reset     → Mulai sesi baru
               • statistik → Info knowledge base

            🔹 TOPIK YANG BISA DITANYAKAN:
               skripsi, cumlaude, beasiswa, kehadiran,
               IPK, SKS, drop out, masa studi

            🔹 CARA KERJA:
               Sistem menggunakan Forward Chaining untuk
               mencocokkan data dengan aturan-aturan di
               Buku Pedoman Akademik secara otomatis.
            """;
    }

    private String getStatisticsMessage() {
        Map<String, Integer> stats = knowledgeBaseDAO.getStatistics();
        return String.format("""
            📊 STATISTIK KNOWLEDGE BASE
            ━━━━━━━━━━━━━━━━━━━━━━━━━━
               Aturan aktif    : %d
               Aturan nonaktif : %d
               Total premis    : %d
               Kategori        : %d
            """,
            stats.getOrDefault("active_rules", 0),
            stats.getOrDefault("inactive_rules", 0),
            stats.getOrDefault("total_premises", 0),
            stats.getOrDefault("categories", 0)
        );
    }

    public String getWelcomeMessage() {
        String aiStatus = mlClassifier.isModelLoaded()
            ? "✅ Model AI aktif (Naive Bayes + TF-IDF, akurasi 99%)"
            : "⚠️ Model AI tidak tersedia, menggunakan rule-based";

        return """
            🎓 Selamat datang di Chatbot Info-Informatika!
            ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

            Saya adalah sistem pakar berbasis AI yang menggabungkan:
            🤖 Machine Learning (Naive Bayes + TF-IDF) untuk
               memahami maksud pertanyaan Anda secara cerdas
            ⚙️ Forward Chaining Expert System untuk menganalisis
               aturan akademik dari Buku Pedoman Informatika

            """ + "            " + aiStatus + "\n" + """

            💬 Anda bisa bertanya dengan bahasa natural:
               "apakah saya masuk cumlaude ipk 4.0?"
               "apa syarat skripsi?"
               "ipk saya 1.8 bahaya ga?"

            📝 Atau masukkan data lengkap:
               Semester: 7, IPK: 3.25, SKS: 130

            Ketik 'bantuan' untuk panduan lengkap.
            """;
    }

    public MahasiswaFrame getCurrentMahasiswa() {
        return currentMahasiswa;
    }

    private String mapIntentToTopic(String mlIntent) {
        if (mlIntent == null) return null;
        return switch (mlIntent.toLowerCase()) {
            case "beasiswa" -> "beasiswa";
            case "cumlaude" -> "cumlaude";
            case "ipk" -> "ipk";
            case "kehadiran" -> "kehadiran";
            case "skripsi" -> "skripsi";
            case "sks" -> "sks";
            case "kelulusan" -> "status";
            case "wisuda" -> "status";
            case "cara_hitung" -> "ipk";
            case "mbkm" -> null; 
            default -> null;
        };
    }

    private String processCourseQuery(ExtractionResult extraction) {
        String semesterVal = findTargetSemester(extraction.getOriginalInput());
        if (semesterVal == null) {
            semesterVal = extraction.getFacts().get("semester");
        }

        if (semesterVal == null) {

            String originalInput = extraction.getOriginalInput();
            CourseRepository courseRepo = new CourseRepository();
            List<Course> matchedCourses = new ArrayList<>();
            String lowerInput = originalInput.toLowerCase();

            String normalizedInput = lowerInput
                .replace("rplbo", "rekayasa perangkat lunak berorientasi obyek")
                .replace("rpl bo", "rekayasa perangkat lunak berorientasi obyek")
                .replace("rpl-bo", "rekayasa perangkat lunak berorientasi obyek")
                .replace("strukdat", "struktur data")
                .replace("alpro", "algoritma pemrograman")
                .replace("jarkom", "jaringan komputer")
                .replace("sbd", "sistem basis data")
                .replace("imk", "interaksi manusia komputer")
                .replace("kp", "kerja praktik");

            for (Course course : courseRepo.getAllCourses()) {
                String courseName = course.getName().toLowerCase();
                String courseCode = course.getCode().toLowerCase();
                if (normalizedInput.contains(courseCode) || 
                    normalizedInput.contains(courseName) ||
                    (courseCode.equals("ti0373") && (lowerInput.contains("rpl") || lowerInput.contains("pbo"))) ||
                    (courseCode.equals("ti0382") && (lowerInput.contains("rpl") || lowerInput.contains("pbo")))) {
                    matchedCourses.add(course);
                }
            }

            if (!matchedCourses.isEmpty()) {
                StringBuilder sb = new StringBuilder();
                sb.append("📋 **INFORMASI PRASYARAT MATA KULIAH**\n");
                sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n");
                for (Course c : matchedCourses) {
                    sb.append("📌 **").append(c.getName()).append(" (").append(c.getCode()).append(")**\n");
                    sb.append("   • **Semester**: ").append(c.getSemester()).append("\n");
                    sb.append("   • **Jenis**: ").append(c.isElective() ? "Pilihan (Elektif)" : "Wajib").append("\n");
                    sb.append("   • **Prasyarat**: ").append(c.getPrereq().equals("-") ? "Tidak ada prasyarat" : c.getPrereq()).append("\n\n");
                }

                String sourcePage = switch (matchedCourses.get(0).getCode().toUpperCase()) {
                    case "EL1133", "MH1013", "MH1033", "TI0203", "TI0012", "TI0021", "TI0033", "TI0043", "MH1083",
                         "TI0052", "TI0061", "TI0073", "TI0082", "TI0093", "TI0103", "TI0113",
                         "TI0133", "TI0141", "TI0153", "TI0161", "TI0173", "TI0181", "TI0193" -> "Halaman 30";
                    case "TI0213", "MH1073", "TI0243", "TI0251", "TI0263", "TI0273", "TI0302", "TI0373", "TI0382",
                         "TI0313", "TI0323" -> "Halaman 31";
                    case "TI0333", "TI0353", "TI0366",
                         "TI5013", "TI5023", "TI5033", "TI4023", "TI4033", 
                         "TI6033", "TI6043", "TI6053", "TI6063", "TI6073", "TI6083", "TI6093",
                         "TI6103", "TI6113", "TI6123", "TI6133", "TI6143", "TI6153",
                         "TI3013", "TI3033", "TI3043" -> "Halaman 32";
                    case "TI3053", "TI3063", "TI8023", "TI8033", "TI8043", "TI8053", "TI8063", "TI8073", "TI8083" -> "Halaman 33";
                    default -> "Halaman 30 - 33";
                };
                sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");
                sb.append("📖 *Sumber: Buku Panduan Akademik Informatika UKDW (").append(sourcePage).append(")*\n");
                return sb.toString();
            }

            return """
                📚 **PENCARIAN MATA KULIAH**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Silakan tentukan semester yang ingin Anda lihat.

                Contoh:
                • "matkul semester 5"
                • "daftar mata kuliah semester 2"
                • "kurikulum semester 4"
                """;
        }

        try {
            int semester = Integer.parseInt(semesterVal);
            if (semester < 1 || semester > 8) {
                return "⚠️ Semester " + semester + " tidak valid. Program Studi Informatika hanya memiliki Semester 1 sampai 8.";
            }

            String cacheKey = "COURSES_SEM_" + semester;
            String cachedResponse = (String) com.chatbot.informatika.util.CacheManager.get(cacheKey);
            if (cachedResponse != null) {
                System.out.println("[Cache] Cache hit for " + cacheKey);
                return cachedResponse;
            }

            CourseRepository courseRepo = new CourseRepository();
            List<Course> semesterCourses = courseRepo.getCoursesBySemester(semester);

            if (semesterCourses.isEmpty()) {
                return "ℹ️ Tidak ada mata kuliah yang terdaftar untuk Semester " + semester + ".";
            }

            StringBuilder sb = new StringBuilder();
            sb.append("📚 **DAFTAR MATA KULIAH SEMESTER ").append(semester).append("**\n");
            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n");

            List<Course> compulsory = semesterCourses.stream().filter(c -> !c.isElective()).toList();
            List<Course> electives = semesterCourses.stream().filter(c -> c.isElective()).toList();

            if (!compulsory.isEmpty()) {
                sb.append("📌 **Mata Kuliah Wajib:**\n");
                for (Course c : compulsory) {
                    sb.append("   • **").append(c.getCode()).append("** - ").append(c.getName()).append("\n");
                    if (c.getPrereq() != null && !c.getPrereq().equals("-")) {
                        sb.append("     *Prasyarat:* ").append(c.getPrereq()).append("\n");
                    }
                }
                sb.append("\n");
            }

            if (!electives.isEmpty()) {
                sb.append("✨ **Mata Kuliah Pilihan:**\n");
                if (semester == 5) sb.append("   *(Batas maksimal pengambilan pilihan bebas: 18 SKS)*\n");
                if (semester == 6) sb.append("   *(Batas maksimal pengambilan pilihan bebas: 15 SKS)*\n");
                if (semester == 7) sb.append("   *(Batas maksimal pengambilan pilihan bebas: 15 SKS)*\n");
                for (Course c : electives) {
                    sb.append("   • **").append(c.getCode()).append("** - ").append(c.getName()).append("\n");
                    if (c.getPrereq() != null && !c.getPrereq().equals("-")) {
                        sb.append("     *Prasyarat:* ").append(c.getPrereq()).append("\n");
                    }
                }
                sb.append("\n");
            }

            String sourcePage = switch (semester) {
                case 1, 2, 3, 4 -> "Halaman 30 - 31";
                case 5, 6, 7 -> "Halaman 31 - 33";
                default -> "Halaman 30 - 33";
            };

            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");
            sb.append("📖 *Sumber: Buku Panduan Akademik Informatika UKDW (").append(sourcePage).append(")*\n");
            if (semester >= 5 && semester <= 7) sb.append("📖 *Ketentuan Elektif: Bab 2 Halaman 16*\n");
            sb.append("💡 *Tips: Pastikan Anda telah memenuhi mata kuliah prasyarat sebelum mengambil kelas tersebut.*");

            String responseText = sb.toString();

            com.chatbot.informatika.util.CacheManager.put(cacheKey, responseText);

            return responseText;

        } catch (NumberFormatException e) {
            return "⚠️ Format semester tidak valid. Pastikan Anda memasukkan format dengan benar (misal: 'semester 5').";
        } catch (Exception e) {
            e.printStackTrace();
            return "⚠️ Maaf, terjadi kesalahan sistem saat memproses jadwal mata kuliah.";
        }
    }

    private String findTargetSemester(String text) {
        if (text == null) return null;

        Pattern p = Pattern.compile("semester\\s+([1-8])", Pattern.CASE_INSENSITIVE);
        Matcher m = p.matcher(text);
        String lastFound = null;
        while (m.find()) {
            lastFound = m.group(1);
        }
        if (lastFound != null) return lastFound;

        if (text.toLowerCase().contains("semester")) {
            Pattern p2 = Pattern.compile("\\b([1-8])\\b");
            Matcher m2 = p2.matcher(text);
            String lastNum = null;
            while (m2.find()) {
                lastNum = m2.group(1);
            }
            return lastNum;
        }

        return null; 
    }

    private boolean matchKeywords(String input, String... keywords) {
        String lower = input.toLowerCase().trim();

        for (String kw : keywords) {
            if (lower.contains(kw.toLowerCase())) {
                return true;
            }
        }

        String[] words = lower.split("[\\s,\\.\\?\\!\\:\\;]+");
        for (String word : words) {
            if (word.length() < 3) continue;
            for (String kw : keywords) {
                String kwLower = kw.toLowerCase();

                if (kwLower.contains(" ")) continue;

                if (kwLower.length() <= 3) continue;

                int threshold = kwLower.length() <= 5 ? 1 : 2;
                if (FuzzyMatcher.isFuzzyMatch(word, kwLower, threshold)) {
                    return true;
                }
            }
        }

        return false;
    }

    private String processAcademicQA(String input) {
        String lower = input.toLowerCase().trim();

        if (matchKeywords(lower, "matkul bebas", "mata kuliah bebas", "pilihan bebas", "elektif", "bebas sks", "matkul pilihan", "mata kuliah pilihan")
            || (matchKeywords(lower, "matkul", "mata kuliah", "sks") && matchKeywords(lower, "bebas", "pilihan", "elektif"))) {

            if (matchKeywords(lower, "semester 5", "sem 5", "semster 5", "smstr 5", "semester5")) {
                return """
                    🎓 **MATA KULIAH PILIHAN BEBAS - SEMESTER 5**
                    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                    • Pada **Semester 5**, batas pengambilan beban mata kuliah pilihan bebas (elektif) adalah maksimal **18 SKS** (setara dengan 6 mata kuliah pilihan).
                    • Nilai total ini melengkapi mata kuliah wajib Semester 5 (Manajemen Proyek TI - 3 SKS) dengan total target SKS semester adalah 21 SKS.
                    • Sebagai catatan, syarat total minimal pilihan bebas untuk kelulusan (wisuda) adalah **9 SKS**.
                    """;
            }
            if (matchKeywords(lower, "semester 6", "sem 6", "semster 6", "smstr 6", "semester6")) {
                return """
                    🎓 **MATA KULIAH PILIHAN BEBAS - SEMESTER 6**
                    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                    • Pada **Semester 6**, batas pengambilan beban mata kuliah pilihan bebas (elektif) adalah maksimal **15 SKS** (setara dengan 5 mata kuliah pilihan).
                    • Nilai total ini melengkapi mata kuliah wajib Semester 6 (Riset TI - 3 SKS dan KKN - 3 SKS) dengan total target SKS semester adalah 21 SKS.
                    • Sebagai catatan, syarat total minimal pilihan bebas untuk kelulusan (wisuda) adalah **9 SKS**.
                    """;
            }
            if (matchKeywords(lower, "semester 7", "sem 7", "semster 7", "smstr 7", "semester7")) {
                return """
                    🎓 **MATA KULIAH PILIHAN BEBAS - SEMESTER 7**
                    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                    • Pada **Semester 7**, batas pengambilan beban mata kuliah pilihan bebas (elektif) adalah maksimal **15 SKS** (setara dengan 5 mata kuliah pilihan).
                    • Nilai total ini melengkapi mata kuliah wajib Semester 7 (Kerja Praktik - 3 SKS) dengan total target SKS semester adalah 18 SKS.
                    • Sebagai catatan, syarat total minimal pilihan bebas untuk kelulusan (wisuda) adalah **9 SKS**.
                    """;
            }

            return """
                🎓 **MATA KULIAH PILIHAN BEBAS (ELEKTIF)**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Untuk program studi Informatika UKDW:
                • **Syarat Pengambilan:**
                  1. Memasuki semester di mana mata kuliah pilihan ditawarkan (umumnya mulai Semester 5).
                  2. Telah lulus mata kuliah prasyarat spesifik untuk masing-masing kelas pilihan yang dituju.
                • **Batas Pengambilan Maksimal:**
                  - **Semester 5**: Maksimal **18 SKS** (setara 6 mata kuliah)
                  - **Semester 6**: Maksimal **15 SKS** (setara 5 mata kuliah)
                  - **Semester 7**: Maksimal **15 SKS** (setara 5 mata kuliah)
                • **Minimal Kelulusan:** Mahasiswa wajib menempuh total minimal **9 SKS** mata kuliah pilihan bebas (elektif) dari seluruh masa studi untuk dapat dinyatakan lulus.

                *(Catatan: Jika Anda masih memiliki jatah SKS di bawah batas maksimal semester tersebut, Anda bebas mengambil mata kuliah pilihan selama prasyaratnya terpenuhi).*
                """;
        }

        if (matchKeywords(lower, "syarat lulus", "syarat kelulusan", "syarat wisuda", "struktur kelulusan", "struktur kurikulum") || 
            (matchKeywords(lower, "minimal sks", "berapa sks", "total sks", "batas sks", "struktur sks") 
             && matchKeywords(lower, "lulus", "kelulusan", "wisuda"))) {
            return """
                🎓 **STRUKTUR KELULUSAN & SKS (SARJANA INFORMATIKA)**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Untuk lulus dari program studi Informatika UKDW, berikut adalah struktur kurikulum dan beban SKS yang wajib dipenuhi:

                • **Minimal Kelulusan:** 144 SKS
                • **Mata Kuliah Wajib:** 36 MK - 94 SKS (65%)
                  - Wajib DIKTI (MKH): 4 MK - 12 SKS (8%)
                  - Keilmuan (Prodi): 32 MK - 82 SKS (57%)
                • **Mata Kuliah Pilihan (MKP):** ±17 MK - Minimal 50 SKS (35%)
                  - MKP-Wajib-Profesi: Minimal 2 MK - Minimal 6 SKS (4%)
                  - MKP-Bebas Prodi: ±12 MK - Minimal 35 SKS (25%)
                  - MKP-Bebas Non Prodi: ±3 MK - Maksimal 9 SKS (6%)

                *Syarat Tambahan Akademik:*
                - Indeks Prestasi Kumulatif (IPK) minimal **2.00**.
                - Tidak ada mata kuliah dengan nilai **E**.
                - Nilai **D** maksimal 10% dari total SKS (maksimum 14 SKS).
                """;
        }

        if (matchKeywords(lower, "syarat skripsi", "syarat ta", "syarat tugas akhir", "ambil skripsi", "ambil ta", "ambil tugas akhir")) {
            return """
                🎓 **SYARAT MENGAMBIL SKRIPSI / TUGAS AKHIR**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Untuk dapat mengambil mata kuliah Skripsi/Tugas Akhir:
                1. Berada di **Semester 7** atau lebih (terdaftar aktif).
                2. Telah menempuh dan lulus minimal **120 SKS**.
                3. IPK Kumulatif minimal **2.00**.
                4. Telah lulus mata kuliah **Riset Teknologi Informasi (RTI)** dengan nilai minimal **C**.
                """;
        }

        if (matchKeywords(lower, "syarat kkn", "ambil kkn", "sks kkn", "minimal sks kkn")) {
            return """
                🎓 **SYARAT MENGAMBIL KULIAH KERJA NYATA (KKN)**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Untuk dapat mengambil mata kuliah KKN:
                1. Telah menyelesaikan dan lulus minimal **90 SKS**.
                2. Tidak memiliki nilai **E** pada mata kuliah yang telah ditempuh.
                """;
        }

        if (matchKeywords(lower, "syarat kp", "syarat kerja praktik", "ambil kp", "ambil kerja praktik") ||
            (matchKeywords(lower, "kp", "kerja praktik") && matchKeywords(lower, "sks", "minimal", "ambil"))) {
            return """
                🎓 **SYARAT MENGAMBIL KERJA PRAKTIK (KP)**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Untuk dapat mengambil mata kuliah Kerja Praktik (KP):
                1. Telah menyelesaikan dan lulus minimal **100 SKS**.
                2. Berstatus sebagai mahasiswa aktif pada semester pengajuan.
                				""";
        }

        if (matchKeywords(lower, "masa studi", "batas semester", "maksimal semester", "drop out", " do ", "batas studi", "dikeluarkan")) {
            return """
                🎓 **BATAS MASA STUDI & DROP OUT (DO)**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                • Batas maksimum masa studi di program studi Informatika UKDW adalah **14 semester** (7 tahun).
                • Evaluasi akademik berkala dilakukan untuk memantau perkembangan belajar mahasiswa.
                • Mahasiswa yang melebihi batas 14 semester tanpa izin perpanjangan resmi akan dinyatakan Drop Out (DO).
                """;
        }

        if (matchKeywords(lower, "cumlaude", "cum laude", "wisuda terbaik", "predikat pujian", "kumlaude", "kumulede")) {
            return """
                🎓 **SYARAT PREDIKAT KELULUSAN CUM LAUDE**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Syarat kelulusan dengan predikat Cum Laude (Dengan Pujian) di UKDW:
                1. Indeks Prestasi Kumulatif (IPK) minimal **3.50**.
                2. Masa studi maksimal **8 semester** (4 tahun).
                3. Tidak pernah memiliki nilai di bawah **C** (tidak ada nilai D atau E).
                4. Tidak ada mata kuliah yang mengulang (pernah tidak lulus/memperbaiki nilai).
                """;
        }

        if (matchKeywords(lower, "batas sks", "maksimal sks", "sks maksimal", "ambil sks") 
            && matchKeywords(lower, "ipk", "semester")) {
            return """
                🎓 **BATAS BEBAN STUDI (SKS) PER SEMESTER**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Beban SKS yang dapat diambil pada semester berikutnya ditentukan oleh IPK semester sebelumnya:
                • **IPK ≥ 3.00**          : Maksimal **24 SKS**
                • **IPK 2.50 – 2.99**     : Maksimal **21 SKS**
                • **IPK 2.00 – 2.49**     : Maksimal **18 SKS**
                • **IPK < 2.00**          : Maksimal **15 SKS**
                """;
        }

        if (matchKeywords(lower, "berapa sks", "beban sks") 
            && matchKeywords(lower, "kp", "kkn", "skripsi", "tugas akhir", "ta")) {
            return """
                🎓 **BEBAN SKS MATA KULIAH TUGAS AKHIR**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Berikut adalah beban kredit (SKS) untuk mata kuliah khusus:
                • **Kerja Praktik (KP)**        : **2 SKS**
                • **Kuliah Kerja Nyata (KKN)**   : **3 SKS**
                • **Skripsi / Tugas Akhir**     : **6 SKS**
                """;
        }

        if (matchKeywords(lower, "toefl", "ucet", "bahasa inggris", "english test")) {
            return """
                🎓 **SYARAT TOEFL / UCET KELULUSAN**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Sebagai syarat kelulusan dan pendaftaran Wisuda di UKDW:
                • Mahasiswa wajib memiliki sertifikat kemampuan Bahasa Inggris **UCET** (Duta Wacana English Test) atau TOEFL resmi.
                • Skor minimum yang harus dicapai adalah **450**.
                """;
        }

        if (matchKeywords(lower, "beasiswa", "bantuan biaya", "biaya kuliah", "gratis kuliah", "bidikmisi", "kip", "beasiwa")) {
            return """
                🎓 **SYARAT BEASISWA PRESTASI AKADEMIK**
                ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                Untuk mendaftar Beasiswa Prestasi Akademik di Informatika UKDW:
                1. Indeks Prestasi Kumulatif (IPK) minimal **3.25**.
                2. Persentase kehadiran perkuliahan minimal **90%**.
                3. Berstatus sebagai mahasiswa **Aktif** pada semester pengajuan.

                Silakan siapkan berkas pendaftaran dan hubungi Biro Kemahasiswaan, Alumni, dan Informasi Akademik (BKA) UKDW untuk informasi pembukaan periode pendaftaran.
                """;
        }

        return null;
    }
}
