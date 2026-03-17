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
 * Controller servlet for user registration.
 * Follows Murach single-servlet MVC pattern (Ch 5/9).
 *
 * GET  /register → show register.jsp
 * POST /register → validate, insert user, redirect to login
 */
@WebServlet(name = "RegisterServlet", urlPatterns = {"/register"})
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // Just show the registration form
        getServletContext()
            .getRequestDispatcher("/register.jsp")
            .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String firstName = request.getParameter("firstName");
        String lastName  = request.getParameter("lastName");
        String email     = request.getParameter("email");
        String password  = request.getParameter("password");
        String confirm   = request.getParameter("confirmPassword");

        // ── Validation ────────────────────────────────────────────────────────
        String error = validate(firstName, lastName, email, password, confirm);

        if (error != null) {
            // Re-show form with error, retain typed values
            request.setAttribute("errorMessage", error);
            request.setAttribute("firstName",    firstName);
            request.setAttribute("lastName",     lastName);
            request.setAttribute("email",        email);
            getServletContext()
                .getRequestDispatcher("/register.jsp")
                .forward(request, response);
            return;
        }

        // ── Check email not already taken ─────────────────────────────────────
        if (UserDB.emailExists(email)) {
            request.setAttribute("errorMessage",
                "An account with that email already exists. Please log in.");
            request.setAttribute("firstName", firstName);
            request.setAttribute("lastName",  lastName);
            request.setAttribute("email",     email);
            getServletContext()
                .getRequestDispatcher("/register.jsp")
                .forward(request, response);
            return;
        }

        // ── Build and insert user ─────────────────────────────────────────────
        User newUser = new User();
        newUser.setFirstName(firstName);
        newUser.setLastName(lastName);
        newUser.setEmail(email);
        newUser.setPassword(password);   // plain text for now
        newUser.setRole("applicant");    // all self-registered users are applicants

        int result = UserDB.insert(newUser);

        if (result == 0) {
            request.setAttribute("errorMessage",
                "A database error occurred. Please try again.");
            getServletContext()
                .getRequestDispatcher("/register.jsp")
                .forward(request, response);
            return;
        }

        // ── Success: PRG — store message in session, redirect to login ────────
        HttpSession session = request.getSession();
        session.setAttribute("successMessage",
            "Account created successfully! Please log in.");
        response.sendRedirect("index.jsp");
    }

    // ── Validation ────────────────────────────────────────────────────────────
    private String validate(String firstName, String lastName,
                            String email,     String password,
                            String confirm) {

        if (isEmpty(firstName))  return "First name is required.";
        if (isEmpty(lastName))   return "Last name is required.";
        if (isEmpty(email))      return "Email address is required.";
        if (!email.contains("@")) return "Please enter a valid email address.";
        if (isEmpty(password))   return "Password is required.";
        if (password.length() < 6)
            return "Password must be at least 6 characters.";
        if (!password.equals(confirm))
            return "Passwords do not match.";
        return null;
    }

    private boolean isEmpty(String s) {
        return s == null || s.trim().isEmpty();
    }
}