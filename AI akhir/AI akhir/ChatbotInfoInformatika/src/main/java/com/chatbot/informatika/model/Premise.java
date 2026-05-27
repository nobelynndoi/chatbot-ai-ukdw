package com.chatbot.informatika.model;

public class Premise {

    private int id;
    private int ruleId;
    private String factName;   
    private String operator;   
    private String factValue;  

    public Premise() {
    }

    public Premise(int ruleId, String factName, String operator, String factValue) {
        this.ruleId = ruleId;
        this.factName = factName;
        this.operator = operator;
        this.factValue = factValue;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getRuleId() {
        return ruleId;
    }

    public void setRuleId(int ruleId) {
        this.ruleId = ruleId;
    }

    public String getFactName() {
        return factName;
    }

    public void setFactName(String factName) {
        this.factName = factName;
    }

    public String getOperator() {
        return operator;
    }

    public void setOperator(String operator) {
        this.operator = operator;
    }

    public String getFactValue() {
        return factValue;
    }

    public void setFactValue(String factValue) {
        this.factValue = factValue;
    }

    @Override
    public String toString() {
        return factName + " " + operator + " " + factValue;
    }
}
