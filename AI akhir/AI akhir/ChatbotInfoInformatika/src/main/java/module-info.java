module com.chatbot.informatika {
    requires javafx.controls;
    requires javafx.fxml;
    requires java.sql;
    requires org.json;

    opens com.chatbot.informatika to javafx.fxml;
    opens com.chatbot.informatika.controller to javafx.fxml;
    opens com.chatbot.informatika.model to javafx.base;

    exports com.chatbot.informatika;
    exports com.chatbot.informatika.controller;
    exports com.chatbot.informatika.model;
    exports com.chatbot.informatika.engine;
    exports com.chatbot.informatika.dao;
    exports com.chatbot.informatika.service;
}
