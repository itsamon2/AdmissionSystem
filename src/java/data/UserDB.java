package data;

import business.User;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data access class for the users table.
 * Follows Murach Chapter 17 DB access pattern.
 */
public class UserDB {

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("MySQL JDBC Driver not found: " + e.getMessage());
            e.printStackTrace();
        }
    }

    // ── Select user by email ──────────────────────────────────────────────
    public static User selectUser(String email) {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection connection = pool.getConnection();
        if (connection == null) return null;

        PreparedStatement ps = null;
        ResultSet rs = null;
        String query = "SELECT * FROM users WHERE email = ?";

        try {
            ps = connection.prepareStatement(query);
            ps.setString(1, email);
            rs = ps.executeQuery();
            if (rs.next()) return mapRow(rs);
            return null;
        } catch (SQLException e) {
            System.err.println("UserDB.selectUser error: " + e.getMessage());
            e.printStackTrace();
            return null;
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(connection);
        }
    }

    // ── Select ALL users (for admin portal) ───────────────────────────────
    public static List<User> selectAll() {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection connection = pool.getConnection();
        List<User> list = new ArrayList<>();
        if (connection == null) return list;

        PreparedStatement ps = null;
        ResultSet rs = null;
        String query = "SELECT * FROM users ORDER BY role, created_at DESC";

        try {
            ps = connection.prepareStatement(query);
            rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
            return list;
        } catch (SQLException e) {
            System.err.println("UserDB.selectAll error: " + e.getMessage());
            e.printStackTrace();
            return list;
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(connection);
        }
    }

    // ── Insert new user ───────────────────────────────────────────────────
    public static int insert(User user) {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection connection = pool.getConnection();
        if (connection == null) return 0;

        PreparedStatement ps = null;
        String query = "INSERT INTO users (email, password, first_name, last_name, role) "
                     + "VALUES (?, ?, ?, ?, ?)";

        try {
            ps = connection.prepareStatement(query);
            ps.setString(1, user.getEmail());
            ps.setString(2, user.getPassword());
            ps.setString(3, user.getFirstName());
            ps.setString(4, user.getLastName());
            ps.setString(5, user.getRole());
            return ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("UserDB.insert error: " + e.getMessage());
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(connection);
        }
    }

    // ── Update password ───────────────────────────────────────────────────
    public static int updatePassword(String email, String newPassword) {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection connection = pool.getConnection();
        if (connection == null) return 0;

        PreparedStatement ps = null;
        String query = "UPDATE users SET password = ? WHERE email = ?";

        try {
            ps = connection.prepareStatement(query);
            ps.setString(1, newPassword);
            ps.setString(2, email);
            return ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("UserDB.updatePassword error: " + e.getMessage());
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(connection);
        }
    }

    // ── Delete user by email (admin only) ─────────────────────────────────
    public static int deleteUser(String email) {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection connection = pool.getConnection();
        if (connection == null) return 0;

        PreparedStatement ps = null;
        String query = "DELETE FROM users WHERE email = ?";

        try {
            ps = connection.prepareStatement(query);
            ps.setString(1, email);
            return ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("UserDB.deleteUser error: " + e.getMessage());
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(connection);
        }
    }

    // ── Check email exists ────────────────────────────────────────────────
    public static boolean emailExists(String email) {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection connection = pool.getConnection();
        if (connection == null) return false;

        PreparedStatement ps = null;
        ResultSet rs = null;
        String query = "SELECT COUNT(*) FROM users WHERE email = ?";

        try {
            ps = connection.prepareStatement(query);
            ps.setString(1, email);
            rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1) > 0;
            return false;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(connection);
        }
    }

    // ── Private: map ResultSet row to User bean ───────────────────────────
    private static User mapRow(ResultSet rs) throws SQLException {
        User user = new User();
        user.setEmail(rs.getString("email"));
        user.setPassword(rs.getString("password"));
        user.setFirstName(rs.getString("first_name"));
        user.setLastName(rs.getString("last_name"));
        user.setRole(rs.getString("role"));
        return user;
    }
}