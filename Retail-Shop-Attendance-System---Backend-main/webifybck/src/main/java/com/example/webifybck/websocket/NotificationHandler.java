
package com.example.webifybck.websocket;

import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.TextWebSocketHandler;

import java.io.IOException;
import java.util.concurrent.CopyOnWriteArraySet;

public class NotificationHandler extends TextWebSocketHandler {

    private static final CopyOnWriteArraySet<WebSocketSession> sessions = new CopyOnWriteArraySet<>();

   

    @Override
    protected void handleTextMessage(WebSocketSession session, TextMessage message) throws IOException {
        // Broadcast received message to all connected clients
        for (WebSocketSession webSocketSession : sessions) {
            if (webSocketSession.isOpen()) {
                webSocketSession.sendMessage(message);
            }
        }
    }

    
    @Override
public void afterConnectionEstablished(WebSocketSession session) {
    System.out.println("WebSocket Connection Established: " + session.getId());
    sessions.add(session);
}

@Override
public void afterConnectionClosed(WebSocketSession session, CloseStatus status) {
    System.out.println("WebSocket Connection Closed: " + session.getId());
    sessions.remove(session);
}


public static void sendNotification(String message) throws IOException {
    System.out.println("Active Sessions: " + sessions.size());

    for (WebSocketSession session : sessions) {
        if (session.isOpen()) {
            System.out.println("Sending: " + message);
            session.sendMessage(new TextMessage(message));
        } else {
            System.err.println("Closed session found");
        }
    }
}

    
    
}
