package com.chatbot.informatika.model;

import java.time.LocalDateTime;

public class ChatMessage {

    public enum Sender {
        USER,   
        BOT     
    }

    private Sender sender;
    private String content;
    private LocalDateTime timestamp;

    public ChatMessage(Sender sender, String content) {
        this.sender = sender;
        this.content = content;
        this.timestamp = LocalDateTime.now();
    }

    public Sender getSender() {
        return sender;
    }

    public String getContent() {
        return content;
    }

    public LocalDateTime getTimestamp() {
        return timestamp;
    }

    public boolean isFromUser() {
        return sender == Sender.USER;
    }

    public boolean isFromBot() {
        return sender == Sender.BOT;
    }
}
