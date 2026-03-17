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
 * Controller servlet for login and logout.
 * Follows Murach single-servlet MVC pattern (Ch 5/9).
 *
 * Role routing:
 *   admin      → /admin      (AdminServlet)
 *   registrar  → /registrar  (RegistrarServlet)
 *   applicant  → /dashboard  (DashboardServlet)
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) action = "view";
        String url = "/index.jsp";
        if (action.equals("logout")) {
            HttpSession session = request.getSession();
            session.invalidate();
            url = "/index.jsp";
        }
        getServletContext()
            .getRequestDispatcher(url)
            .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) action = "login";

        if (action.equals("login")) {
            String url = loginUser(request, response);
            // Success — redirect for a fresh GET request
            // Prevents 405 when forwarding POST to a GET-only servlet
            if (url.equals("/dashboard") ||
                url.equals("/registrar")  ||
                url.equals("/admin")) {
                response.sendRedirect(request.getContextPath() + url);
            } else {
                // Failed login — forward back with error message
                getServletContext()
                    .getRequestDispatcher(url)
                    .forward(request, response);
            }
        } else {
            getServletContext()
                .getRequestDispatcher("/index.jsp")
                .forward(request, response);
        }
    }

    private String loginUser(HttpServletRequest request,
                             HttpServletResponse response) {
        String email    = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || email.isEmpty() ||
            password == null || password.isEmpty()) {
            request.setAttribute("message", "Please fill in both email and password.");
            return "/index.jsp";
        }

        User user = UserDB.selectUser(email);

        if (user == null) {
            request.setAttribute("message", "No user found with that email address.");
            return "/index.jsp";
        } else if (!user.getPassword().equals(password)) {
            request.setAttribute("message", "Incorrect password. Please try again.");
            return "/index.jsp";
        } else {
            user.setLoggedIn(true);
            HttpSession session = request.getSession();
            session.setAttribute("user", user);

            // Route each role to its own portal
            switch (user.getRole()) {
                case "admin":     return "/admin";
                case "registrar": return "/registrar";
                default:          return "/dashboard";
            }
        }
    }
}