<%--
    Document   : application_confirmation.jsp
    Description: Shown after successful application submission (PRG pattern)
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    business.User sessionUser = (business.User) session.getAttribute("user");
    if (sessionUser == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    String successMsg = (String) session.getAttribute("successMessage");
    business.Application submittedApp =
        (business.Application) session.getAttribute("submittedApp");
    session.removeAttribute("successMessage");
    session.removeAttribute("submittedApp");

    if (successMsg == null) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }
    request.setAttribute("successMessage", successMsg);
    request.setAttribute("submittedApp",   submittedApp);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Application Submitted - University Admission System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/styles/main.css"/>
</head>
<body>
    <%@ include file="/includes/header.jsp" %>
    <main>
        <div class="confirm-wrapper">
            <div class="confirm-card">
                <div class="confirm-header">
                    <div class="check-circle">&#10003;</div>
                    <h2>Application Submitted Successfully!</h2>
                    <p><c:out value="${successMessage}"/></p>
                </div>
                <div class="confirm-body">
                    <div class="summary-grid">
                        <div class="summary-item">
                            <div class="summary-label">Full Name</div>
                            <div class="summary-value">
                                <c:out value="${submittedApp.firstName}"/>
                                <c:out value="${submittedApp.lastName}"/>
                            </div>
                        </div>
                        <div class="summary-item">
                            <div class="summary-label">Email</div>
                            <div class="summary-value">
                                <c:out value="${submittedApp.email}"/>
                            </div>
                        </div>
                        <div class="summary-item">
                            <div class="summary-label">Program Applied</div>
                            <div class="summary-value">
                                <c:out value="${submittedApp.programApplied}"/>
                            </div>
                        </div>
                        <div class="summary-item">
                            <div class="summary-label">Faculty</div>
                            <div class="summary-value">
                                <c:out value="${submittedApp.faculty}"/>
                            </div>
                        </div>
                        <div class="summary-item">
                            <div class="summary-label">Previous School</div>
                            <div class="summary-value">
                                <c:out value="${submittedApp.previousSchool}"/>
                            </div>
                        </div>
                        <div class="summary-item">
                            <div class="summary-label">Status</div>
                            <div class="summary-value">
                                <span class="badge badge-pending">Pending</span>
                            </div>
                        </div>
                    </div>
                    <div class="notice-box">
                        <strong>&#8505; What happens next?</strong><br>
                        Your application is now under review. You will be notified
                        once a decision has been made. The review process typically
                        takes 7–14 working days. You can track your status on your
                        dashboard at any time.
                    </div>
                    <div class="actions">
                        <%-- ✅ Links go through /dashboard servlet, not JSP directly --%>
                        <a href="${pageContext.request.contextPath}/dashboard"
                           class="btn-primary">
                            &#8592; Go to My Dashboard
                        </a>
                        <a href="${pageContext.request.contextPath}/application?action=showForm"
                           class="btn-secondary">
                            View My Application
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </main>
    <%@ include file="/includes/footer.jsp" %>
</body>
</html>
