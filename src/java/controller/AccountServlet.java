package controller;

import business.User;
import data.UserDB;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Handles Manage Account and Change Password for all roles.
 * URL: /account
 * GET  actions: showAccount
 * POST actions: changePassword
 */
@WebServlet(name = "AccountServlet", urlPatterns = {"/account"})
public class AccountServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        // Read and clear session messages
        String msg = (String) session.getAttribute("successMessage");
        if (msg != null) {
            session.removeAttribute("successMessage");
            request.setAttribute("successMessage", msg);
        }

        getServletContext()
            .getRequestDispatcher("/manage_account.jsp")
            .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) action = "";

        if (action.equals("changePassword")) {
            changePassword(request, response, user);
        } else {
            response.sendRedirect(request.getContextPath() + "/account");
        }
    }

    // ── Change password ───────────────────────────────────────────────────
    private void changePassword(HttpServletRequest request,
                                HttpServletResponse response,
                                User user)
            throws ServletException, IOException {

        String currentPassword = request.getParameter("currentPassword");
        String newPassword     = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        // Validate current password
        if (!user.getPassword().equals(currentPassword)) {
            request.setAttribute("errorMessage",
                "Current password is incorrect.");
            getServletContext()
                .getRequestDispatcher("/manage_account.jsp")
                .forward(request, response);
            return;
        }

        // Validate new password
        if (newPassword == null || newPassword.length() < 6) {
            request.setAttribute("errorMessage",
                "New password must be at least 6 characters.");
            getServletContext()
                .getRequestDispatcher("/manage_account.jsp")
                .forward(request, response);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("errorMessage",
                "New passwords do not match.");
            getServletContext()
                .getRequestDispatcher("/manage_account.jsp")
                .forward(request, response);
            return;
        }

        if (newPassword.equals(currentPassword)) {
            request.setAttribute("errorMessage",
                "New password must be different from current password.");
            getServletContext()
                .getRequestDispatcher("/manage_account.jsp")
                .forward(request, response);
            return;
        }

        // Update password in DB
        int result = UserDB.updatePassword(user.getEmail(), newPassword);

        if (result == 0) {
            request.setAttribute("errorMessage",
                "Database error. Please try again.");
            getServletContext()
                .getRequestDispatcher("/manage_account.jsp")
                .forward(request, response);
            return;
        }

        // Update password in session so user stays logged in
        user.setPassword(newPassword);
        request.getSession().setAttribute("user", user);

        // PRG — success
        HttpSession session = request.getSession();
        session.setAttribute("successMessage",
            "Password changed successfully!");

        // Redirect back to their dashboard
        switch (user.getRole()) {
            case "admin":     response.sendRedirect(request.getContextPath() + "/admin");      break;
            case "registrar": response.sendRedirect(request.getContextPath() + "/registrar");  break;
            default:          response.sendRedirect(request.getContextPath() + "/dashboard");  break;
        }
    }
}