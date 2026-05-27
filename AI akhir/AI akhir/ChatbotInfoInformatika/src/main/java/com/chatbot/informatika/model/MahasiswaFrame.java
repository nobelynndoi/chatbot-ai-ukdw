package com.chatbot.informatika.model;

import java.util.HashMap;
import java.util.Map;
import java.util.Set;

public class MahasiswaFrame {

    private String nama;
    private String nim;
    private final Map<String, String> facts;

    public MahasiswaFrame() {
        this.facts = new HashMap<>();
    }

    public MahasiswaFrame(String nama, String nim) {
        this.nama = nama;
        this.nim = nim;
        this.facts = new HashMap<>();

        if (nama != null && !nama.isEmpty()) {
            this.facts.put("nama", nama);
        }
        if (nim != null && !nim.isEmpty()) {
            this.facts.put("nim", nim);
        }
    }

    public String getNama() {
        return nama;
    }

    public void setNama(String nama) {
        this.nama = nama;
        this.facts.put("nama", nama);
    }

    public String getNim() {
        return nim;
    }

    public void setNim(String nim) {
        this.nim = nim;
        this.facts.put("nim", nim);
    }

    public void setFact(String factName, String factValue) {
        facts.put(factName.toLowerCase().trim(), factValue.trim());
    }

    public String getFact(String factName) {
        return facts.get(factName.toLowerCase().trim());
    }

    public boolean hasFact(String factName) {
        return facts.containsKey(factName.toLowerCase().trim());
    }

    public void removeFact(String factName) {
        facts.remove(factName.toLowerCase().trim());
    }

    public Map<String, String> getAllFacts() {
        return new HashMap<>(facts);
    }

    public Set<String> getFactNames() {
        return facts.keySet();
    }

    public void clearFacts() {
        facts.clear();
    }

    public void addFacts(Map<String, String> newFacts) {
        for (Map.Entry<String, String> entry : newFacts.entrySet()) {
            setFact(entry.getKey(), entry.getValue());
        }
    }

    @Override
    public String toString() {
        StringBuilder sb = new StringBuilder();
        sb.append("=== Profil Mahasiswa ===\n");
        if (nama != null) sb.append("Nama : ").append(nama).append("\n");
        if (nim != null) sb.append("NIM  : ").append(nim).append("\n");
        sb.append("--- Fakta ---\n");
        for (Map.Entry<String, String> entry : facts.entrySet()) {
            if (!entry.getKey().equals("nama") && !entry.getKey().equals("nim")) {
                sb.append(entry.getKey()).append(" = ").append(entry.getValue()).append("\n");
            }
        }
        return sb.toString();
    }
}
