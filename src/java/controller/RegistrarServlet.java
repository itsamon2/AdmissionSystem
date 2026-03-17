package controller;

import business.Application;
import business.User;
import data.ApplicationDB;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Controller servlet for the Registrar Portal.
 * Follows Murach single-servlet MVC pattern (Ch 5/9).
 *
 * URL: /registrar
 * GET  actions: "showPortal"
 * POST actions: "updateStatus"
 */
@WebServlet(name = "RegistrarServlet", urlPatterns = {"/registrar"})
public class RegistrarServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // Security: must be logged in as registrar or admin
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }
        if (!user.getRole().equals("registrar") &&
            !user.getRole().equals("admin")) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        // Load all applications from DB
        List<Application> applications = ApplicationDB.selectAll();

        // Compute stats from real data
        int total      = applications.size();
        int pending    = 0;
        int review     = 0;
        int accepted   = 0;
        int rejected   = 0;

        for (Application app : applications) {
            switch (app.getStatus()) {
                case "Pending":      pending++;  break;
                case "Under Review": review++;   break;
                case "Accepted":     accepted++; break;
                case "Rejected":     rejected++; break;
            }
        }

        // Pass to JSP
        request.setAttribute("applications", applications);
        request.setAttribute("total",        total);
        request.setAttribute("pending",      pending);
        request.setAttribute("review",       review);
        request.setAttribute("accepted",     accepted);
        request.setAttribute("rejected",     rejected);

        getServletContext()
            .getRequestDispatcher("/registrar_portal.jsp")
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
        if (!user.getRole().equals("registrar") &&
            !user.getRole().equals("admin")) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) action = "";

        if (action.equals("updateStatus")) {
            String idStr     = request.getParameter("applicationId");
            String newStatus = request.getParameter("newStatus");

            if (idStr != null && newStatus != null) {
                try {
                    int id = Integer.parseInt(idStr);
                    ApplicationDB.updateStatus(id, newStatus);
                } catch (NumberFormatException e) {
                    // invalid id — ignore
                }
            }
        }

        // PRG — redirect back to portal after POST
        response.sendRedirect(request.getContextPath() + "/registrar");
    }
}