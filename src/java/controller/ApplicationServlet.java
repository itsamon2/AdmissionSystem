package controller;

import business.Application;
import business.User;
import data.ApplicationDB;
import java.io.IOException;
import java.sql.Date;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Controller servlet for the Application module.
 * Follows Murach Chapter 5 / Chapter 9 single-servlet MVC pattern.
 *
 * URL pattern: /application
 * Actions (GET):  "showForm", "viewConfirmation"
 * Actions (POST): "submitApplication", "updateStatus"
 */
@WebServlet(name = "ApplicationServlet", urlPatterns = {"/application"})
public class ApplicationServlet extends HttpServlet {

    // ── GET handler ───────────────────────────────────────────────────────────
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

        String action = request.getParameter("action");
        if (action == null) action = "showForm";

        String url = "/application_form.jsp";

        switch (action) {

            case "showForm":
                Application existing =
                    ApplicationDB.selectByEmail(user.getEmail());
                if (existing != null) {
                    request.setAttribute("application", existing);
                } else {
                    Application blank = new Application();
                    blank.setFirstName(user.getFirstName());
                    blank.setLastName(user.getLastName());
                    blank.setEmail(user.getEmail());
                    blank.setApplicantEmail(user.getEmail());
                    request.setAttribute("application", blank);
                }
                url = "/application_form.jsp";
                break;

            case "viewConfirmation":
                url = "/application_confirmation.jsp";
                break;

            default:
                url = "/application_form.jsp";
        }

        getServletContext()
            .getRequestDispatcher(url)
            .forward(request, response);
    }

    // ── POST handler ──────────────────────────────────────────────────────────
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
        if (action == null) action = "submitApplication";

        switch (action) {
            case "submitApplication":
                submitApplication(request, response, user);
                break;
            case "updateStatus":
                updateStatus(request, response, user);
                break;
            default:
                response.sendRedirect(request.getContextPath() +
                    "/application?action=showForm");
        }
    }

    // ── Private: submit application ───────────────────────────────────────────
    private void submitApplication(HttpServletRequest request,
                                   HttpServletResponse response,
                                   User user)
            throws ServletException, IOException {

        // ✅ Block resubmission — one application per user
        Application existing = ApplicationDB.selectByEmail(user.getEmail());
        if (existing != null) {
            request.setAttribute("application", existing);
            request.setAttribute("errorMessage",
                "You have already submitted an application. " +
                "You cannot submit more than one application.");
            getServletContext()
                .getRequestDispatcher("/application_form.jsp")
                .forward(request, response);
            return;
        }

        String firstName      = request.getParameter("firstName");
        String lastName       = request.getParameter("lastName");
        String email          = request.getParameter("email");
        String phone          = request.getParameter("phone");
        String gender         = request.getParameter("gender");
        String dobStr         = request.getParameter("dateOfBirth");
        String nationalId     = request.getParameter("nationalId");
        String nationality    = request.getParameter("nationality");
        String program        = request.getParameter("programApplied");
        String faculty        = request.getParameter("faculty");
        String prevSchool     = request.getParameter("previousSchool");
        String yearCompletion = request.getParameter("yearOfCompletion");
        String meanGrade      = request.getParameter("meanGrade");

        String errorMessage = validate(
            firstName, lastName, email, phone, gender,
            dobStr, nationalId, nationality, program,
            faculty, prevSchool, yearCompletion, meanGrade
        );

        if (errorMessage != null) {
            Application app = buildBean(
                firstName, lastName, email, phone, gender, dobStr,
                nationalId, nationality, program, faculty,
                prevSchool, yearCompletion, meanGrade, user.getEmail()
            );
            request.setAttribute("application", app);
            request.setAttribute("errorMessage", errorMessage);
            getServletContext()
                .getRequestDispatcher("/application_form.jsp")
                .forward(request, response);
            return;
        }

        Application app = buildBean(
            firstName, lastName, email, phone, gender, dobStr,
            nationalId, nationality, program, faculty,
            prevSchool, yearCompletion, meanGrade, user.getEmail()
        );

        int result = ApplicationDB.insert(app);

        if (result == 0) {
            request.setAttribute("application", app);
            request.setAttribute("errorMessage",
                "A database error occurred. Please try again.");
            getServletContext()
                .getRequestDispatcher("/application_form.jsp")
                .forward(request, response);
            return;
        }

        // PRG — Post/Redirect/Get (Murach Ch 10)
        HttpSession session = request.getSession();
        session.setAttribute("successMessage",
            "Your application has been submitted successfully!");
        session.setAttribute("submittedApp", app);
        response.sendRedirect(request.getContextPath() +
            "/application?action=viewConfirmation");
    }

    // ── Private: update status (registrar only) ───────────────────────────────
    private void updateStatus(HttpServletRequest request,
                              HttpServletResponse response,
                              User user)
            throws ServletException, IOException {

        if (!user.getRole().equals("registrar") &&
            !user.getRole().equals("admin")) {
            response.sendRedirect(request.getContextPath() +
                "/registrar_portal.jsp");
            return;
        }

        String idStr     = request.getParameter("applicationId");
        String newStatus = request.getParameter("newStatus");

        if (idStr == null || newStatus == null) {
            response.sendRedirect(request.getContextPath() +
                "/registrar_portal.jsp");
            return;
        }

        try {
            int id = Integer.parseInt(idStr);
            ApplicationDB.updateStatus(id, newStatus);
        } catch (NumberFormatException e) {
            // invalid ID — redirect back
        }

        response.sendRedirect(request.getContextPath() + "/registrar_portal.jsp");
    }

    // ── Validation ────────────────────────────────────────────────────────────
    private String validate(String firstName, String lastName, String email,
                            String phone,      String gender,   String dob,
                            String nationalId, String nationality,
                            String program,    String faculty,
                            String prevSchool, String yearComp, String grade) {

        if (isEmpty(firstName))   return "First name is required.";
        if (isEmpty(lastName))    return "Last name is required.";
        if (isEmpty(email))       return "Email address is required.";
        if (!email.contains("@")) return "Please enter a valid email address.";
        if (isEmpty(phone))       return "Phone number is required.";
        if (isEmpty(gender))      return "Please select a gender.";
        if (isEmpty(dob))         return "Date of birth is required.";
        if (isEmpty(nationalId))  return "National ID / Passport number is required.";
        if (isEmpty(nationality)) return "Nationality is required.";
        if (isEmpty(program))     return "Please select a program.";
        if (isEmpty(faculty))     return "Please select a faculty.";
        if (isEmpty(prevSchool))  return "Previous school name is required.";
        if (isEmpty(yearComp))    return "Year of completion is required.";
        if (isEmpty(grade))       return "Mean grade is required.";
        return null;
    }

    private boolean isEmpty(String s) {
        return s == null || s.trim().isEmpty();
    }

    // ── Bean builder ──────────────────────────────────────────────────────────
    private Application buildBean(String firstName, String lastName,
                                  String email,     String phone,
                                  String gender,    String dobStr,
                                  String nationalId, String nationality,
                                  String program,   String faculty,
                                  String prevSchool, String yearComp,
                                  String meanGrade,  String applicantEmail) {
        Application app = new Application();
        app.setFirstName(firstName);
        app.setLastName(lastName);
        app.setEmail(email);
        app.setPhone(phone);
        app.setGender(gender);
        app.setNationalId(nationalId);
        app.setNationality(nationality);
        app.setProgramApplied(program);
        app.setFaculty(faculty);
        app.setPreviousSchool(prevSchool);
        app.setYearOfCompletion(yearComp);
        app.setMeanGrade(meanGrade);
        app.setApplicantEmail(applicantEmail);

        if (dobStr != null && !dobStr.isEmpty()) {
            try {
                app.setDateOfBirth(Date.valueOf(dobStr));
            } catch (IllegalArgumentException e) {
                // leave null
            }
        }
        return app;
    }
}