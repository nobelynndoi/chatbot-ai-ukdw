package com.chatbot.informatika.dao;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.URISyntaxException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class DatabaseManager {

    private static final String DB_FOLDER = "data";
    private static final String DB_NAME = "knowledge_base.db";
    private static final String SEED_SQL_FILE = "data/seed_rules.sql";

    private static DatabaseManager instance;
    private Connection connection;
    private final String dbPath;

    private DatabaseManager() {
        System.out.println("[DB-DEBUG] Current Working Directory: " + System.getProperty("user.dir"));

        Path dataDir = null;
        Path[] candidates = {
            Paths.get(DB_FOLDER),
            Paths.get("ChatbotInfoInformatika", DB_FOLDER),

            resolveFromClasspath()
        };

        for (Path candidate : candidates) {
            if (candidate != null && Files.exists(candidate)) {
                dataDir = candidate;
                System.out.println("[DB-DEBUG] Found data dir at: " + dataDir.toAbsolutePath());
                break;
            }
        }

        if (dataDir == null) {
            dataDir = Paths.get(DB_FOLDER);
            System.out.println("[DB-DEBUG] Using default data dir: " + dataDir.toAbsolutePath());
        }

        try {
            if (!Files.exists(dataDir)) {
                Files.createDirectories(dataDir);
                System.out.println("[DB-DEBUG] Created data dir: " + dataDir.toAbsolutePath());
            }
        } catch (IOException e) {
            System.err.println("Gagal membuat folder data: " + e.getMessage());
        }
        this.dbPath = dataDir.resolve(DB_NAME).toString();
        System.out.println("[DB-DEBUG] DB Path resolved to: " + this.dbPath);
    }

    private static Path resolveFromClasspath() {
        try {
            var codeSource = DatabaseManager.class.getProtectionDomain().getCodeSource();
            if (codeSource != null && codeSource.getLocation() != null) {
                Path classPath = Paths.get(codeSource.getLocation().toURI());

                Path projectRoot = classPath;
                for (int i = 0; i < 5; i++) {
                    projectRoot = projectRoot.getParent();
                    if (projectRoot == null) break;
                    Path candidate = projectRoot.resolve(DB_FOLDER);
                    if (Files.exists(candidate)) {
                        return candidate;
                    }
                }
            }
        } catch (Exception e) {

        }
        return null;
    }

    public static synchronized DatabaseManager getInstance() {
        if (instance == null) {
            instance = new DatabaseManager();
        }
        return instance;
    }

    public Connection getConnection() throws SQLException {
        if (connection == null || connection.isClosed()) {
            String url = "jdbc:sqlite:" + dbPath;
            connection = DriverManager.getConnection(url);

            try (Statement stmt = connection.createStatement()) {
                stmt.execute("PRAGMA foreign_keys = ON");
            }

            System.out.println("[DB] Terhubung ke database: " + dbPath);

            initializeDatabase();
        }
        return connection;
    }

    private void initializeDatabase() {
        Path seedPath = Paths.get(SEED_SQL_FILE);
        if (!Files.exists(seedPath) && Files.exists(Paths.get("ChatbotInfoInformatika", SEED_SQL_FILE))) {
            seedPath = Paths.get("ChatbotInfoInformatika", SEED_SQL_FILE);
        }
        System.out.println("[DB-DEBUG] Seed path resolved to: " + seedPath.toAbsolutePath() + " (Exists: " + Files.exists(seedPath) + ")");

        if (Files.exists(seedPath)) {
            try {
                String sql = Files.readString(seedPath);
                executeSqlScript(sql);
                System.out.println("[DB] Database berhasil diinisialisasi dari: " + seedPath);
            } catch (IOException e) {
                System.err.println("[DB] Gagal membaca seed file: " + e.getMessage());
                createTablesManually();
            }
        } else {

            System.out.println("[DB] Seed file tidak ditemukan (" + seedPath + "). Membuat tabel secara manual...");
            createTablesManually();
        }
    }

    private void executeSqlScript(String script) {

        String[] lines = script.split("\n");
        StringBuilder cleaned = new StringBuilder();
        for (String line : lines) {
            String trimmedLine = line.trim();
            if (!trimmedLine.startsWith("--")) {

                int commentIdx = trimmedLine.indexOf("--");
                if (commentIdx > 0) {

                    boolean inStr = false;
                    for (int i = 0; i < commentIdx; i++) {
                        if (trimmedLine.charAt(i) == '\'') inStr = !inStr;
                    }
                    if (!inStr) {
                        trimmedLine = trimmedLine.substring(0, commentIdx);
                    }
                }
                cleaned.append(trimmedLine).append(" ");
            }
        }

        List<String> statements = new ArrayList<>();
        StringBuilder current = new StringBuilder();
        int parenDepth = 0;
        boolean inString = false;

        for (int i = 0; i < cleaned.length(); i++) {
            char c = cleaned.charAt(i);

            if (c == '\'' && !inString) {
                inString = true;
            } else if (c == '\'' && inString) {
                inString = false;
            }

            if (!inString) {
                if (c == '(') parenDepth++;
                else if (c == ')') parenDepth--;
                else if (c == ';' && parenDepth == 0) {
                    String sql = current.toString().trim();
                    if (!sql.isEmpty()) {
                        statements.add(sql);
                    }
                    current = new StringBuilder();
                    continue;
                }
            }

            current.append(c);
        }

        String last = current.toString().trim();
        if (!last.isEmpty()) {
            statements.add(last);
        }

        try (Statement stmt = connection.createStatement()) {
            for (String sql : statements) {
                try {
                    stmt.execute(sql);
                } catch (SQLException e) {

                    if (!e.getMessage().contains("UNIQUE constraint")) {
                        System.err.println("[DB] Warning SQL: " + e.getMessage());
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[DB] Gagal menjalankan script SQL: " + e.getMessage());
        }
    }

    private void createTablesManually() {
        String ddl = """
            CREATE TABLE IF NOT EXISTS rule_categories (
                id          INTEGER PRIMARY KEY AUTOINCREMENT,
                name        TEXT NOT NULL UNIQUE,
                description TEXT
            );

            CREATE TABLE IF NOT EXISTS rules (
                id              INTEGER PRIMARY KEY AUTOINCREMENT,
                rule_code       TEXT NOT NULL UNIQUE,
                rule_name       TEXT NOT NULL,
                category_id     INTEGER,
                conclusion      TEXT NOT NULL,
                priority        INTEGER DEFAULT 0,
                is_active       INTEGER DEFAULT 1,
                source_page     TEXT,
                keywords        TEXT DEFAULT '',
                created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (category_id) REFERENCES rule_categories(id)
            );

            CREATE TABLE IF NOT EXISTS rule_premises (
                id          INTEGER PRIMARY KEY AUTOINCREMENT,
                rule_id     INTEGER NOT NULL,
                fact_name   TEXT NOT NULL,
                operator    TEXT NOT NULL,
                fact_value  TEXT NOT NULL,
                FOREIGN KEY (rule_id) REFERENCES rules(id) ON DELETE CASCADE
            );

            CREATE INDEX IF NOT EXISTS idx_premises_rule ON rule_premises(rule_id);
            CREATE INDEX IF NOT EXISTS idx_premises_fact ON rule_premises(fact_name);
            CREATE INDEX IF NOT EXISTS idx_rules_active ON rules(is_active);
            CREATE INDEX IF NOT EXISTS idx_rules_code ON rules(rule_code);
        """;
        executeSqlScript(ddl);
        System.out.println("[DB] Tabel berhasil dibuat (tanpa seed data).");
    }

    public void closeConnection() {
        try {
            if (connection != null && !connection.isClosed()) {
                connection.close();
                System.out.println("[DB] Koneksi database ditutup.");
            }
        } catch (SQLException e) {
            System.err.println("[DB] Gagal menutup koneksi: " + e.getMessage());
        }
    }

    public String getDbPath() {
        return dbPath;
    }
}
