package com.chatbot.informatika.dao;

import com.chatbot.informatika.model.Premise;
import com.chatbot.informatika.model.Rule;

import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class KnowledgeBaseDAO {

    private final DatabaseManager dbManager;

    public KnowledgeBaseDAO() {
        this.dbManager = DatabaseManager.getInstance();
    }

    public List<Rule> getAllActiveRules() {
        List<Rule> rules = new ArrayList<>();
        Map<Integer, Rule> ruleMap = new HashMap<>();

        String sqlRules = """
            SELECT r.id, r.rule_code, r.rule_name, r.category_id,
                   COALESCE(c.name, 'Umum') AS category_name,
                   r.conclusion, r.priority, r.is_active, r.source_page,
                   COALESCE(r.keywords, '') AS keywords
            FROM rules r
            LEFT JOIN rule_categories c ON r.category_id = c.id
            WHERE r.is_active = 1
            ORDER BY r.priority DESC
        """;

        String sqlPremises = """
            SELECT id, rule_id, fact_name, operator, fact_value
            FROM rule_premises
            WHERE rule_id IN (SELECT id FROM rules WHERE is_active = 1)
            ORDER BY rule_id, id
        """;

        try {
            Connection conn = dbManager.getConnection();

            try (PreparedStatement ps = conn.prepareStatement(sqlRules);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Rule rule = new Rule();
                    rule.setId(rs.getInt("id"));
                    rule.setRuleCode(rs.getString("rule_code"));
                    rule.setRuleName(rs.getString("rule_name"));
                    rule.setCategoryId(rs.getInt("category_id"));
                    rule.setCategoryName(rs.getString("category_name"));
                    rule.setConclusion(rs.getString("conclusion"));
                    rule.setPriority(rs.getInt("priority"));
                    rule.setActive(rs.getInt("is_active") == 1);
                    rule.setSourcePage(rs.getString("source_page"));
                    rule.setKeywords(rs.getString("keywords"));
                    rules.add(rule);
                    ruleMap.put(rule.getId(), rule);
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(sqlPremises);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Premise premise = new Premise();
                    premise.setId(rs.getInt("id"));
                    premise.setRuleId(rs.getInt("rule_id"));
                    premise.setFactName(rs.getString("fact_name"));
                    premise.setOperator(rs.getString("operator"));
                    premise.setFactValue(rs.getString("fact_value"));

                    Rule rule = ruleMap.get(premise.getRuleId());
                    if (rule != null) {
                        rule.addPremise(premise);
                    }
                }
            }

            System.out.println("[DAO] Loaded " + rules.size() + " active rules from knowledge base.");

        } catch (SQLException e) {
            System.err.println("[DAO] Error loading rules: " + e.getMessage());
            e.printStackTrace();
        }

        return rules;
    }

    public List<Rule> getRulesByCategory(String categoryName) {
        List<Rule> allRules = getAllActiveRules();
        List<Rule> filtered = new ArrayList<>();
        for (Rule rule : allRules) {
            if (rule.getCategoryName() != null &&
                rule.getCategoryName().equalsIgnoreCase(categoryName)) {
                filtered.add(rule);
            }
        }
        return filtered;
    }

    public List<Rule> searchRulesByKeywords(java.util.Set<String> topics) {
        List<Rule> allRules = getAllActiveRules();
        List<Rule> matched = new ArrayList<>();

        for (Rule rule : allRules) {
            String ruleKeywords = rule.getKeywords().toLowerCase();
            String ruleName = rule.getRuleName().toLowerCase();
            String conclusion = rule.getConclusion().toLowerCase();

            for (String topic : topics) {
                String topicLower = topic.toLowerCase();

                if (ruleKeywords.contains(topicLower) ||
                    ruleName.contains(topicLower) ||
                    conclusion.contains(topicLower)) {
                    matched.add(rule);
                    break;
                }
            }
        }

        return matched;
    }

    public List<Rule> searchRulesByText(String text) {
        List<Rule> allRules = getAllActiveRules();
        List<Rule> matched = new ArrayList<>();

        if (text == null || text.trim().isEmpty()) return matched;

        String cleaned = text.toLowerCase().replaceAll("[^a-z0-9\\s]", " ");
        String[] words = cleaned.split("\\s+");

        Map<Rule, Integer> ruleScores = new HashMap<>();

        for (Rule rule : allRules) {

            String ruleKeywords = " " + rule.getKeywords().toLowerCase() + " ";
            String ruleName = " " + rule.getRuleName().toLowerCase() + " ";
            String conclusion = " " + rule.getConclusion().toLowerCase() + " ";

            int score = 0;
            for (String word : words) {
                if (word.length() <= 3 && !word.equals("lan") && !word.equals("sks") && !word.equals("ipk")) continue; 

                String paddedWord = " " + word + " ";
                if (ruleKeywords.contains(paddedWord)) score += 3;
                else if (ruleName.contains(paddedWord)) score += 2;
                else if (conclusion.contains(paddedWord)) score += 1;
            }

            if (score >= 5) {
                ruleScores.put(rule, score);
                matched.add(rule);
            }
        }

        matched.sort((r1, r2) -> ruleScores.get(r2).compareTo(ruleScores.get(r1)));

        if (!matched.isEmpty()) {
            int maxScore = ruleScores.get(matched.get(0));
            int threshold = Math.max(5, maxScore / 2);

            List<Rule> filtered = new ArrayList<>();
            for (Rule r : matched) {
                if (ruleScores.get(r) >= threshold) {
                    filtered.add(r);
                }
                if (filtered.size() >= 3) break;
            }
            matched = filtered;
        }

        return matched;
    }

    public int importFromCSV(String rulesFilePath, String premisesFilePath) {
        int importedCount = 0;

        try {
            Connection conn = dbManager.getConnection();
            conn.setAutoCommit(false); 

            try (BufferedReader reader = new BufferedReader(new FileReader(rulesFilePath))) {
                String header = reader.readLine(); 
                if (header == null) {
                    System.err.println("[DAO] File rules CSV kosong.");
                    return 0;
                }

                String line;
                while ((line = reader.readLine()) != null) {
                    String[] cols = parseCSVLine(line);
                    if (cols.length < 4) continue;

                    String ruleCode = cols[0].trim();
                    String ruleName = cols[1].trim();
                    String category = cols[2].trim();
                    String conclusion = cols[3].trim();
                    int priority = cols.length > 4 ? parseIntSafe(cols[4].trim(), 0) : 0;
                    String sourcePage = cols.length > 5 ? cols[5].trim() : "";

                    int categoryId = getOrCreateCategory(conn, category);

                    String sql = """
                        INSERT OR REPLACE INTO rules
                        (rule_code, rule_name, category_id, conclusion, priority, source_page)
                        VALUES (?, ?, ?, ?, ?, ?)
                    """;
                    try (PreparedStatement ps = conn.prepareStatement(sql)) {
                        ps.setString(1, ruleCode);
                        ps.setString(2, ruleName);
                        ps.setInt(3, categoryId);
                        ps.setString(4, conclusion);
                        ps.setInt(5, priority);
                        ps.setString(6, sourcePage);
                        ps.executeUpdate();
                        importedCount++;
                    }
                }
            }

            try (BufferedReader reader = new BufferedReader(new FileReader(premisesFilePath))) {
                String header = reader.readLine(); 
                if (header == null) {
                    System.err.println("[DAO] File premises CSV kosong.");
                    conn.commit();
                    return importedCount;
                }

                String line;
                while ((line = reader.readLine()) != null) {
                    String[] cols = parseCSVLine(line);
                    if (cols.length < 4) continue;

                    String ruleCode = cols[0].trim();
                    String factName = cols[1].trim();
                    String operator = cols[2].trim();
                    String factValue = cols[3].trim();

                    int ruleId = getRuleIdByCode(conn, ruleCode);
                    if (ruleId == -1) {
                        System.err.println("[DAO] Rule code '" + ruleCode + "' tidak ditemukan. Premis diabaikan.");
                        continue;
                    }

                    String sql = """
                        INSERT INTO rule_premises (rule_id, fact_name, operator, fact_value)
                        VALUES (?, ?, ?, ?)
                    """;
                    try (PreparedStatement ps = conn.prepareStatement(sql)) {
                        ps.setInt(1, ruleId);
                        ps.setString(2, factName);
                        ps.setString(3, operator);
                        ps.setString(4, factValue);
                        ps.executeUpdate();
                    }
                }
            }

            conn.commit();
            conn.setAutoCommit(true);
            System.out.println("[DAO] Import selesai. " + importedCount + " rules berhasil di-import.");

        } catch (IOException e) {
            System.err.println("[DAO] Error membaca file CSV: " + e.getMessage());
        } catch (SQLException e) {
            System.err.println("[DAO] Error SQL saat import: " + e.getMessage());
        }

        return importedCount;
    }

    public Map<String, Integer> getStatistics() {
        Map<String, Integer> stats = new HashMap<>();
        try {
            Connection conn = dbManager.getConnection();

            String[] queries = {
                "SELECT COUNT(*) FROM rules WHERE is_active = 1",
                "SELECT COUNT(*) FROM rules WHERE is_active = 0",
                "SELECT COUNT(*) FROM rule_premises",
                "SELECT COUNT(*) FROM rule_categories"
            };
            String[] keys = {"active_rules", "inactive_rules", "total_premises", "categories"};

            for (int i = 0; i < queries.length; i++) {
                try (PreparedStatement ps = conn.prepareStatement(queries[i]);
                     ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        stats.put(keys[i], rs.getInt(1));
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[DAO] Error getting statistics: " + e.getMessage());
        }
        return stats;
    }

    private int getOrCreateCategory(Connection conn, String categoryName) throws SQLException {

        String selectSql = "SELECT id FROM rule_categories WHERE name = ?";
        try (PreparedStatement ps = conn.prepareStatement(selectSql)) {
            ps.setString(1, categoryName);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("id");
                }
            }
        }

        String insertSql = "INSERT INTO rule_categories (name) VALUES (?)";
        try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, categoryName);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        }
        return -1;
    }

    private int getRuleIdByCode(Connection conn, String ruleCode) throws SQLException {
        String sql = "SELECT id FROM rules WHERE rule_code = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, ruleCode);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("id");
                }
            }
        }
        return -1;
    }

    private String[] parseCSVLine(String line) {
        List<String> result = new ArrayList<>();
        boolean inQuotes = false;
        StringBuilder current = new StringBuilder();

        for (int i = 0; i < line.length(); i++) {
            char c = line.charAt(i);
            if (c == '"') {
                inQuotes = !inQuotes;
            } else if (c == ',' && !inQuotes) {
                result.add(current.toString());
                current = new StringBuilder();
            } else {
                current.append(c);
            }
        }
        result.add(current.toString());

        return result.toArray(new String[0]);
    }

    private int parseIntSafe(String value, int defaultVal) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }
}
