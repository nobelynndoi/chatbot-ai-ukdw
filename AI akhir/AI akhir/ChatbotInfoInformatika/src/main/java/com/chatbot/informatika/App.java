package com.chatbot.informatika;

import com.chatbot.informatika.controller.ChatController;
import com.chatbot.informatika.dao.DatabaseManager;
import javafx.application.Application;
import javafx.fxml.FXMLLoader;
import javafx.scene.Parent;
import javafx.scene.Scene;
import javafx.scene.image.Image;
import javafx.stage.Stage;

import java.io.IOException;

public class App extends Application {

    @Override
    public void start(Stage primaryStage) throws IOException {

        try {
            DatabaseManager.getInstance().getConnection();
            System.out.println("[App] Database berhasil diinisialisasi.");
        } catch (Exception e) {
            System.err.println("[App] Gagal inisialisasi database: " + e.getMessage());
            e.printStackTrace();
        }

        FXMLLoader loader = new FXMLLoader(
            getClass().getResource("chat-view.fxml")
        );
        Parent root = loader.load();

        Scene scene = new Scene(root, 800, 650);

        String css = getClass().getResource("styles.css").toExternalForm();
        scene.getStylesheets().add(css);

        primaryStage.setTitle("🎓 Chatbot Info-Informatika — Forward Chaining Expert System");
        primaryStage.setScene(scene);
        primaryStage.setMinWidth(600);
        primaryStage.setMinHeight(500);

        primaryStage.setOnCloseRequest(event -> {
            DatabaseManager.getInstance().closeConnection();
            System.out.println("[App] Aplikasi ditutup.");
        });

        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
