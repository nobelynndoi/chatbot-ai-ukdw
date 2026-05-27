package com.chatbot.informatika.controller;

import com.chatbot.informatika.model.ChatMessage;
import com.chatbot.informatika.model.ChatMessage.Sender;
import com.chatbot.informatika.service.ChatService;

import javafx.animation.FadeTransition;
import javafx.animation.TranslateTransition;
import javafx.application.Platform;
import javafx.fxml.FXML;
import javafx.fxml.Initializable;
import javafx.geometry.Pos;
import javafx.scene.control.*;
import javafx.scene.layout.*;
import javafx.util.Duration;
import javafx.concurrent.Task;

import java.net.URL;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.ResourceBundle;

public class ChatController implements Initializable {

    @FXML private VBox chatContainer;
    @FXML private ScrollPane chatScrollPane;
    @FXML private TextField inputField;
    @FXML private Button sendButton;
    @FXML private Label hintLabel;
    @FXML private BorderPane rootPane;

    private ChatService chatService;
    private List<ChatMessage> messageHistory;

    private static final DateTimeFormatter TIME_FORMAT =
        DateTimeFormatter.ofPattern("HH:mm");

    @Override
    public void initialize(URL url, ResourceBundle resourceBundle) {
        chatService = new ChatService();
        messageHistory = new ArrayList<>();

        chatContainer.heightProperty().addListener((obs, oldVal, newVal) -> {
            Platform.runLater(() -> chatScrollPane.setVvalue(1.0));
        });

        Platform.runLater(() -> {
            String welcome = chatService.getWelcomeMessage();
            addBotMessage(welcome, true);
        });

        Platform.runLater(() -> inputField.requestFocus());
    }

    @FXML
    private void handleSend() {
        String input = inputField.getText();
        if (input == null || input.trim().isEmpty()) {
            return;
        }

        addUserMessage(input.trim());

        inputField.clear();
        inputField.setDisable(true);
        sendButton.setDisable(true);

        HBox loadingBubble = addLoadingBubble();

        Task<String> task = new Task<String>() {
            @Override
            protected String call() throws Exception {

                return chatService.processInput(input.trim());
            }
        };

        task.setOnSucceeded(e -> {
            chatContainer.getChildren().remove(loadingBubble);
            addBotMessage(task.getValue(), false);
            inputField.setDisable(false);
            sendButton.setDisable(false);
            inputField.requestFocus();
        });

        task.setOnFailed(e -> {
            chatContainer.getChildren().remove(loadingBubble);
            addBotMessage("⚠️ Maaf, terjadi kesalahan internal sistem.", false);
            inputField.setDisable(false);
            sendButton.setDisable(false);
            inputField.requestFocus();
            task.getException().printStackTrace();
        });

        new Thread(task).start();
    }

    @FXML
    private void handleHelp() {
        String response = chatService.processInput("bantuan");
        addUserMessage("📖 Bantuan");
        addBotMessage(response, false);
    }

    @FXML
    private void handleStats() {
        String response = chatService.processInput("statistik");
        addUserMessage("📊 Statistik");
        addBotMessage(response, false);
    }

    @FXML
    private void handleProfile() {
        String response = chatService.processInput("profil");
        addUserMessage("👤 Profil");
        addBotMessage(response, false);
    }

    @FXML
    private void handleReset() {
        String response = chatService.processInput("reset");
        addUserMessage("🔄 Reset");
        addBotMessage(response, false);
    }

    private void addUserMessage(String text) {
        ChatMessage msg = new ChatMessage(Sender.USER, text);
        messageHistory.add(msg);

        HBox wrapper = new HBox();
        wrapper.getStyleClass().add("user-bubble-wrapper");
        wrapper.setAlignment(Pos.CENTER_RIGHT);
        wrapper.setMaxWidth(Double.MAX_VALUE);

        VBox column = new VBox(2);
        column.setAlignment(Pos.TOP_RIGHT);
        column.setMaxWidth(500);

        Label senderLabel = new Label("Anda");
        senderLabel.getStyleClass().add("user-sender-label");

        VBox bubble = new VBox();
        bubble.getStyleClass().add("user-bubble");
        bubble.setMaxWidth(500);

        Label messageLabel = new Label(text);
        messageLabel.getStyleClass().add("user-label");
        messageLabel.setWrapText(true);
        messageLabel.setMaxWidth(460);

        bubble.getChildren().add(messageLabel);

        Label timeLabel = new Label(msg.getTimestamp().format(TIME_FORMAT));
        timeLabel.getStyleClass().add("timestamp-label");

        column.getChildren().addAll(senderLabel, bubble, timeLabel);

        Region spacer = new Region();
        HBox.setHgrow(spacer, Priority.ALWAYS);

        wrapper.getChildren().addAll(spacer, column);

        applyEntryAnimation(wrapper);

        chatContainer.getChildren().add(wrapper);
    }

    private void addBotMessage(String text, boolean isWelcome) {
        ChatMessage msg = new ChatMessage(Sender.BOT, text);
        messageHistory.add(msg);

        HBox wrapper = new HBox();
        wrapper.getStyleClass().add("bot-bubble-wrapper");
        wrapper.setAlignment(Pos.CENTER_LEFT);
        wrapper.setMaxWidth(Double.MAX_VALUE);

        VBox column = new VBox(2);
        column.setAlignment(Pos.TOP_LEFT);
        column.setMaxWidth(550);

        Label senderLabel = new Label("🤖 Bot Informatika");
        senderLabel.getStyleClass().add("bot-sender-label");

        VBox bubble = new VBox();
        bubble.getStyleClass().add(isWelcome ? "welcome-bubble" : "bot-bubble");
        bubble.setMaxWidth(550);

        Label messageLabel = new Label(text);
        messageLabel.getStyleClass().add("bot-label");
        messageLabel.setWrapText(true);
        messageLabel.setMaxWidth(510);

        bubble.getChildren().add(messageLabel);

        Label timeLabel = new Label(msg.getTimestamp().format(TIME_FORMAT));
        timeLabel.getStyleClass().add("timestamp-label");

        column.getChildren().addAll(senderLabel, bubble, timeLabel);

        Region spacer = new Region();
        HBox.setHgrow(spacer, Priority.ALWAYS);

        wrapper.getChildren().addAll(column, spacer);

        applyEntryAnimation(wrapper);

        chatContainer.getChildren().add(wrapper);
    }

    private void applyEntryAnimation(HBox wrapper) {
        wrapper.setOpacity(0);

        FadeTransition fadeIn = new FadeTransition(Duration.millis(300), wrapper);
        fadeIn.setFromValue(0.0);
        fadeIn.setToValue(1.0);

        TranslateTransition slideUp = new TranslateTransition(Duration.millis(250), wrapper);
        slideUp.setFromY(15);
        slideUp.setToY(0);

        fadeIn.play();
        slideUp.play();
    }

    private HBox addLoadingBubble() {
        HBox wrapper = new HBox();
        wrapper.getStyleClass().add("bot-bubble-wrapper");
        wrapper.setAlignment(Pos.CENTER_LEFT);
        wrapper.setMaxWidth(Double.MAX_VALUE);

        VBox bubble = new VBox();
        bubble.getStyleClass().add("bot-bubble");

        Label loadingLabel = new Label("Sedang memproses...");
        loadingLabel.getStyleClass().add("bot-label");

        bubble.getChildren().add(loadingLabel);
        wrapper.getChildren().add(bubble);

        applyEntryAnimation(wrapper);
        chatContainer.getChildren().add(wrapper);
        return wrapper;
    }
}
