package com.chatbot.informatika.model;

import java.util.ArrayList;
import java.util.List;

public class Rule {

    private int id;
    private String ruleCode;      
    private String ruleName;      
    private int categoryId;
    private String categoryName;  
    private String conclusion;    
    private int priority;         
    private boolean active;       
    private String sourcePage;    
    private String keywords;      
    private List<Premise> premises; 

    public Rule() {
        this.premises = new ArrayList<>();
        this.active = true;
        this.priority = 0;
        this.keywords = "";
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getRuleCode() {
        return ruleCode;
    }

    public void setRuleCode(String ruleCode) {
        this.ruleCode = ruleCode;
    }

    public String getRuleName() {
        return ruleName;
    }

    public void setRuleName(String ruleName) {
        this.ruleName = ruleName;
    }

    public int getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(int categoryId) {
        this.categoryId = categoryId;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    public String getConclusion() {
        return conclusion;
    }

    public void setConclusion(String conclusion) {
        this.conclusion = conclusion;
    }

    public int getPriority() {
        return priority;
    }

    public void setPriority(int priority) {
        this.priority = priority;
    }

    public boolean isActive() {
        return active;
    }

    public void setActive(boolean active) {
        this.active = active;
    }

    public String getSourcePage() {
        return sourcePage;
    }

    public void setSourcePage(String sourcePage) {
        this.sourcePage = sourcePage;
    }

    public String getKeywords() {
        return keywords;
    }

    public void setKeywords(String keywords) {
        this.keywords = keywords;
    }

    public List<Premise> getPremises() {
        return premises;
    }

    public void setPremises(List<Premise> premises) {
        this.premises = premises;
    }

    public void addPremise(Premise premise) {
        this.premises.add(premise);
    }

    @Override
    public String toString() {
        StringBuilder sb = new StringBuilder();
        sb.append("[").append(ruleCode).append("] ").append(ruleName).append("\n");
        sb.append("  IF ");
        for (int i = 0; i < premises.size(); i++) {
            if (i > 0) sb.append("     AND ");
            sb.append(premises.get(i).toString()).append("\n");
        }
        sb.append("  THEN ").append(conclusion);
        return sb.toString();
    }
}
