package data;

import java.sql.*;
import java.util.*;

public class ConnectionPool {
    
    private static ConnectionPool pool = null;
    
    private List<Connection> availableConnections;
    private List<Connection> usedConnections;
    private static final int MAX_CONNECTIONS = 10;
    
    private String url;
    private String username;
    private String password;
    
    private ConnectionPool() {
        availableConnections = new ArrayList<>();
        usedConnections = new ArrayList<>();
        
        // ✅ FIXED: Updated URL with timezone and SSL params
        url = "jdbc:mysql://localhost:3306/admission_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
        username = "root";
        password = "556041";
        
        try {
            // ✅ FIXED: Updated to modern MySQL driver class name
            Class.forName("com.mysql.cj.jdbc.Driver");
            // Initialize pool with 5 connections
            for (int i = 0; i < 5; i++) {
                availableConnections.add(createConnection());
            }
            System.out.println("ConnectionPool initialized successfully with 5 connections.");
        } catch (ClassNotFoundException e) {
            System.err.println("MySQL JDBC Driver not found: " + e.getMessage());
            e.printStackTrace();
        } catch (SQLException e) {
            System.err.println("Failed to initialize connections: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    public static synchronized ConnectionPool getInstance() {
        if (pool == null) {
            pool = new ConnectionPool();
        }
        return pool;
    }
    
    private Connection createConnection() throws SQLException {
        return DriverManager.getConnection(url, username, password);
    }
    
    public synchronized Connection getConnection() {
        if (availableConnections.isEmpty()) {
            if (usedConnections.size() < MAX_CONNECTIONS) {
                try {
                    availableConnections.add(createConnection());
                } catch (SQLException e) {
                    System.err.println("Failed to create new connection: " + e.getMessage());
                    e.printStackTrace();
                    return null;
                }
            } else {
                System.err.println("Connection pool exhausted. Max connections: " + MAX_CONNECTIONS);
                return null;
            }
        }
        
        Connection connection = availableConnections.remove(availableConnections.size() - 1);
        usedConnections.add(connection);
        return connection;
    }
    
    public synchronized void freeConnection(Connection connection) {
        if (connection != null) {
            usedConnections.remove(connection);
            availableConnections.add(connection);
        }
    }
    
    public synchronized void closeAllConnections() {
        closeConnections(availableConnections);
        closeConnections(usedConnections);
    }
    
    private void closeConnections(List<Connection> connections) {
        for (Connection c : connections) {
            try {
                if (c != null && !c.isClosed()) {
                    c.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        connections.clear();
    }
    
    // Utility: check pool status
    public synchronized int getAvailableCount() {
        return availableConnections.size();
    }
    
    public synchronized int getUsedCount() {
        return usedConnections.size();
    }
}