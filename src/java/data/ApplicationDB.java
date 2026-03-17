package data;

import business.Application;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data access class for the applications table.
 *
 * Follows Murach Chapter 17 pattern:
 *  - Static methods only (no instance needed)
 *  - Uses ConnectionPool (Chapter 18 pattern)
 *  - Uses DBUtil for safe resource cleanup
 *  - PreparedStatements for all queries (SQL injection prevention)
 */
public class ApplicationDB {

    // ── INSERT (new application) ──────────────────────────────────────────────
    /**
     * Inserts a new application record.
     * @return 1 on success, 0 on failure
     */
    public static int insert(Application app) {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection     conn = pool.getConnection();

        if (conn == null) {
            System.err.println("ApplicationDB.insert: no DB connection available.");
            return 0;
        }

        PreparedStatement ps = null;
        String query =
            "INSERT INTO applications " +
            "(first_name, last_name, email, phone, gender, date_of_birth, " +
            " national_id, nationality, program_applied, faculty, " +
            " previous_school, year_of_completion, mean_grade, " +
            " status, applicant_email) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try {
            ps = conn.prepareStatement(query);
            ps.setString(1,  app.getFirstName());
            ps.setString(2,  app.getLastName());
            ps.setString(3,  app.getEmail());
            ps.setString(4,  app.getPhone());
            ps.setString(5,  app.getGender());
            ps.setDate(6,    app.getDateOfBirth());
            ps.setString(7,  app.getNationalId());
            ps.setString(8,  app.getNationality());
            ps.setString(9,  app.getProgramApplied());
            ps.setString(10, app.getFaculty());
            ps.setString(11, app.getPreviousSchool());
            ps.setString(12, app.getYearOfCompletion());
            ps.setString(13, app.getMeanGrade());
            ps.setString(14, app.getStatus());
            ps.setString(15, app.getApplicantEmail());

            return ps.executeUpdate();

        } catch (SQLException e) {
            System.err.println("ApplicationDB.insert error: " + e.getMessage());
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(conn);
        }
    }

    // ── SELECT by applicant email ─────────────────────────────────────────────
    /**
     * Returns the latest application for a given user email.
     * Used on the applicant dashboard to show current status.
     */
    public static Application selectByEmail(String applicantEmail) {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection     conn = pool.getConnection();

        if (conn == null) return null;

        PreparedStatement ps = null;
        ResultSet         rs = null;
        String query =
            "SELECT * FROM applications WHERE applicant_email = ? " +
            "ORDER BY submitted_at DESC LIMIT 1";

        try {
            ps = conn.prepareStatement(query);
            ps.setString(1, applicantEmail);
            rs = ps.executeQuery();

            if (rs.next()) {
                return mapRow(rs);
            }
            return null;

        } catch (SQLException e) {
            System.err.println("ApplicationDB.selectByEmail error: " + e.getMessage());
            e.printStackTrace();
            return null;
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(conn);
        }
    }

    // ── SELECT by ID ──────────────────────────────────────────────────────────
    public static Application selectById(int id) {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection     conn = pool.getConnection();

        if (conn == null) return null;

        PreparedStatement ps = null;
        ResultSet         rs = null;
        String query = "SELECT * FROM applications WHERE id = ?";

        try {
            ps = conn.prepareStatement(query);
            ps.setInt(1, id);
            rs = ps.executeQuery();

            if (rs.next()) {
                return mapRow(rs);
            }
            return null;

        } catch (SQLException e) {
            System.err.println("ApplicationDB.selectById error: " + e.getMessage());
            e.printStackTrace();
            return null;
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(conn);
        }
    }

    // ── SELECT ALL (for registrar portal) ────────────────────────────────────
    public static List<Application> selectAll() {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection     conn = pool.getConnection();

        List<Application> list = new ArrayList<>();
        if (conn == null) return list;

        PreparedStatement ps = null;
        ResultSet         rs = null;
        String query = "SELECT * FROM applications ORDER BY submitted_at DESC";

        try {
            ps = conn.prepareStatement(query);
            rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;

        } catch (SQLException e) {
            System.err.println("ApplicationDB.selectAll error: " + e.getMessage());
            e.printStackTrace();
            return list;
        } finally {
            DBUtil.closeResultSet(rs);
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(conn);
        }
    }

    // ── UPDATE status (registrar approves/rejects) ────────────────────────────
    /**
     * Updates only the status field of an application.
     * Called by registrar accept/reject actions.
     * @return 1 on success, 0 on failure
     */
    public static int updateStatus(int id, String newStatus) {
        ConnectionPool pool = ConnectionPool.getInstance();
        Connection     conn = pool.getConnection();

        if (conn == null) return 0;

        PreparedStatement ps = null;
        String query = "UPDATE applications SET status = ? WHERE id = ?";

        try {
            ps = conn.prepareStatement(query);
            ps.setString(1, newStatus);
            ps.setInt(2, id);
            return ps.executeUpdate();

        } catch (SQLException e) {
            System.err.println("ApplicationDB.updateStatus error: " + e.getMessage());
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.closePreparedStatement(ps);
            pool.freeConnection(conn);
        }
    }

    // ── Private helper: map ResultSet row → Application bean ─────────────────
    private static Application mapRow(ResultSet rs) throws SQLException {
        Application app = new Application();
        app.setId(rs.getInt("id"));
        app.setFirstName(rs.getString("first_name"));
        app.setLastName(rs.getString("last_name"));
        app.setEmail(rs.getString("email"));
        app.setPhone(rs.getString("phone"));
        app.setGender(rs.getString("gender"));
        app.setDateOfBirth(rs.getDate("date_of_birth"));
        app.setNationalId(rs.getString("national_id"));
        app.setNationality(rs.getString("nationality"));
        app.setProgramApplied(rs.getString("program_applied"));
        app.setFaculty(rs.getString("faculty"));
        app.setPreviousSchool(rs.getString("previous_school"));
        app.setYearOfCompletion(rs.getString("year_of_completion"));
        app.setMeanGrade(rs.getString("mean_grade"));
        app.setStatus(rs.getString("status"));
        app.setApplicantEmail(rs.getString("applicant_email"));
        // submitted_at may be null on first load
        if (rs.getTimestamp("submitted_at") != null) {
            app.setSubmittedAt(rs.getTimestamp("submitted_at").toString());
        }
        return app;
    }
}