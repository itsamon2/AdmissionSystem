package controller;

import business.Application;
import business.User;
import data.ApplicationDB;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Loads applicant dashboard data from DB before forwarding to the JSP.
 * URL: /dashboard
 *
 * The applicant_dashboard.jsp should never be accessed directly —
 * always go through this servlet so real data is loaded.
 */
@WebServlet(name = "DashboardServlet", urlPatterns = {"/dashboard"})
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // Security: must be logged in
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        // Staff go to registrar portal, not applicant dashboard
        if (user.getRole().equals("registrar") ||
            user.getRole().equals("admin")) {
            response.sendRedirect(request.getContextPath() + "/registrar_portal.jsp");
            return;
        }

        // Load this applicant's most recent application from DB
        Application app = ApplicationDB.selectByEmail(user.getEmail());

        // Pass to JSP — will be null if not yet submitted
        request.setAttribute("application", app);

        getServletContext()
            .getRequestDispatcher("/applicant_dashboard.jsp")
            .forward(request, response);
    }
}