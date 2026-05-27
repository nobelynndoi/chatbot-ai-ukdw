package com.chatbot.informatika.model;

public class Course {
    private final String code;
    private final String name;
    private final int semester;
    private final String prereq;
    private final boolean isElective;

    public Course(String code, String name, int semester, String prereq, boolean isElective) {
        this.code = code;
        this.name = name;
        this.semester = semester;
        this.prereq = prereq;
        this.isElective = isElective;
    }

    public String getCode() {
        return code;
    }

    public String getName() {
        return name;
    }

    public int getSemester() {
        return semester;
    }

    public String getPrereq() {
        return prereq;
    }

    public boolean isElective() {
        return isElective;
    }
}
