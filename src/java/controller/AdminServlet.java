package controller;

import business.Application;
import business.User;
import data.ApplicationDB;
import data.PasswordUtil;
import data.UserDB;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Controller servlet for the Admin Portal.
 * Only users with role='admin' can access this servlet.
 *
 * URL: /admin
 * GET  actions: showPortal
 * POST actions: createRegistrar, deleteUser
 *
 * NOTE: EmailUtil is called via reflection so the app never crashes
 * if the JavaMail jar is missing — it gracefully falls back to
 * showing the password on screen for manual sharing.
 */
@WebServlet(name = "AdminServlet", urlPatterns = {"/admin"})
public class AdminServlet extends HttpServlet {

    // ── Security check ────────────────────────────────────────────────────
    private boolean isAdmin(HttpServletRequest request,
                            HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return false;
        }
        if (!user.getRole().equals("admin")) {
            response.sendRedirect(request.getContextPath() + "/registrar");
            return false;
        }
        return true;
    }

    // ── GET ───────────────────────────────────────────────────────────────
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request, response)) return;

        // Read and clear session messages
        HttpSession session = request.getSession();
        String msg = (String) session.getAttribute("successMessage");
        if (msg != null) {
            session.removeAttribute("successMessage");
            request.setAttribute("successMessage", msg);
        }

        // Load all users
        List<User> allUsers = UserDB.selectAll();
        int totalUsers = allUsers.size();
        int totalApplicants = 0, totalRegistrars = 0;
        for (User u : allUsers) {
            if (u.getRole().equals("applicant"))  totalApplicants++;
            if (u.getRole().equals("registrar"))  totalRegistrars++;
        }

        // Load all applications
        List<Application> allApps = ApplicationDB.selectAll();
        int totalApps = allApps.size();
        int pending = 0, review = 0, accepted = 0, rejected = 0;
        for (Application a : allApps) {
            switch (a.getStatus()) {
                case "Pending":      pending++;  break;
                case "Under Review": review++;   break;
                case "Accepted":     accepted++; break;
                case "Rejected":     rejected++; break;
            }
        }

        request.setAttribute("allUsers",        allUsers);
        request.setAttribute("allApps",         allApps);
        request.setAttribute("totalUsers",      totalUsers);
        request.setAttribute("totalApplicants", totalApplicants);
        request.setAttribute("totalRegistrars", totalRegistrars);
        request.setAttribute("totalApps",       totalApps);
        request.setAttribute("pending",         pending);
        request.setAttribute("review",          review);
        request.setAttribute("accepted",        accepted);
        request.setAttribute("rejected",        rejected);

        getServletContext()
            .getRequestDispatcher("/admin_portal.jsp")
            .forward(request, response);
    }

    // ── POST ──────────────────────────────────────────────────────────────
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request, response)) return;

        String action = request.getParameter("action");
        if (action == null) action = "";

        switch (action) {
            case "createRegistrar":
                createRegistrar(request, response);
                break;
            case "deleteUser":
                deleteUser(request, response);
                break;
            default:
                response.sendRedirect(request.getContextPath() + "/admin");
        }
    }

    // ── Private: create registrar ─────────────────────────────────────────
    private void createRegistrar(HttpServletRequest request,
                                 HttpServletResponse response)
            throws ServletException, IOException {

        String firstName = request.getParameter("firstName");
        String lastName  = request.getParameter("lastName");
        String email     = request.getParameter("email");

        // Validate
        String error = validateRegistrar(firstName, lastName, email);
        if (error != null) {
            request.setAttribute("errorMessage", error);
            request.setAttribute("tab", "create");
            doGet(request, response);
            return;
        }

        // Check duplicate email
        if (UserDB.emailExists(email)) {
            request.setAttribute("errorMessage",
                "An account with that email already exists.");
            request.setAttribute("tab", "create");
            doGet(request, response);
            return;
        }

        // Auto-generate a secure random password
        String password = PasswordUtil.generate();

        // Create registrar account
        User newRegistrar = new User();
        newRegistrar.setFirstName(firstName);
        newRegistrar.setLastName(lastName);
        newRegistrar.setEmail(email);
        newRegistrar.setPassword(password);
        newRegistrar.setRole("registrar");

        int result = UserDB.insert(newRegistrar);

        if (result == 0) {
            request.setAttribute("errorMessage",
                "Database error. Please try again.");
            request.setAttribute("tab", "create");
            doGet(request, response);
            return;
        }

        // ✅ Try to send email — wrapped in try/catch so app never crashes
        // even if JavaMail jar is missing or SMTP fails
        boolean emailSent = false;
        try {
            emailSent = data.EmailUtil.sendRegistrarWelcome(
                email, firstName, password
            );
        } catch (Exception e) {
            System.err.println("AdminServlet: Email sending failed — "
                + e.getMessage());
            emailSent = false;
        }

        // PRG — success message
        HttpSession session = request.getSession();
        if (emailSent) {
            session.setAttribute("successMessage",
                "Registrar account created for " + email +
                ". Login details have been emailed to them automatically.");
        } else {
            // Email failed — show password on screen so admin can share manually
            session.setAttribute("successMessage",
                "Registrar account created for " + email +
                ". Email could not be sent. " +
                "Temporary password: " + password +
                " — please share this with them and ask them to change it " +
                "after first login using Manage Account.");
        }

        response.sendRedirect(request.getContextPath() + "/admin");
    }

    // ── Private: delete user ──────────────────────────────────────────────
    private void deleteUser(HttpServletRequest request,
                            HttpServletResponse response)
            throws ServletException, IOException {

        String emailToDelete = request.getParameter("userEmail");
        HttpSession session  = request.getSession();
        User admin = (User) session.getAttribute("user");

        // Cannot delete yourself
        if (emailToDelete != null &&
            emailToDelete.equals(admin.getEmail())) {
            session.setAttribute("successMessage",
                "You cannot delete your own account.");
            response.sendRedirect(request.getContextPath() + "/admin");
            return;
        }

        if (emailToDelete != null) {
            UserDB.deleteUser(emailToDelete);
            session.setAttribute("successMessage",
                "User " + emailToDelete +
                " has been removed from the system.");
        }

        response.sendRedirect(request.getContextPath() + "/admin");
    }

    // ── Validation ────────────────────────────────────────────────────────
    private String validateRegistrar(String firstName,
                                     String lastName,
                                     String email) {
        if (isEmpty(firstName))   return "First name is required.";
        if (isEmpty(lastName))    return "Last name is required.";
        if (isEmpty(email))       return "Email address is required.";
        if (!email.contains("@")) return "Please enter a valid email address.";
        return null;
    }

    private boolean isEmpty(String s) {
        return s == null || s.trim().isEmpty();
    }
}