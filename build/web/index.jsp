<%--
    Document   : index.jsp
    Description: Login page — also shows success message after registration
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Read and clear session success message (set by RegisterServlet after PRG) --%>
<%
    String successMsg = (String) session.getAttribute("successMessage");
    if (successMsg != null) {
        session.removeAttribute("successMessage");
        request.setAttribute("successMessage", successMsg);
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>University Admission System - Login</title>
    <link rel="stylesheet" href="styles/main.css" type="text/css"/>
</head>
<body>

    <%@ include file="/includes/header.jsp" %>

    <main>
        <div class="login-container">
            <h2>University Admission Portal</h2>
            <p class="subtitle">Access your application or manage admissions</p>

            <%-- Success message after registration --%>
            <c:if test="${not empty successMessage}">
                <div style="background:#d4edda;color:#155724;padding:1rem;
                            border-radius:4px;margin-bottom:1.5rem;
                            border:1px solid #c3e6cb;font-size:0.92rem;">
                    &#10003; <c:out value="${successMessage}"/>
                </div>
            </c:if>

            <%-- Error / info message from LoginServlet --%>
            <c:if test="${not empty message}">
                <div class="error-message">
                    <p><c:out value="${message}"/></p>
                </div>
            </c:if>

            <%-- Login Form --%>
            <form action="${pageContext.request.contextPath}/login" method="post" class="login-form">
                <input type="hidden" name="action" value="login">

                <div class="form-group">
                    <label for="email">Email Address:</label>
                    <input type="email" id="email" name="email"
                           value="<c:out value='${user.email}'/>"
                           placeholder="Enter your email" required>
                </div>

                <div class="form-group">
                    <label for="password">Password:</label>
                    <input type="password" id="password" name="password"
                           placeholder="Enter your password" required>
                </div>

                <div class="form-group">
                    <button type="submit" class="btn-login">Sign In</button>
                </div>

                <div class="form-links">
                    <a href="${pageContext.request.contextPath}/register">Create new account</a> |
                    <a href="forgot_password.jsp">Forgot password?</a>
                </div>
            </form>

            <div class="system-info">
                <h3>New Applicants</h3>
                <p>If you are a new applicant, please
                   <a href="${pageContext.request.contextPath}/register">register here</a>
                   to start your admission application process.</p>

                <h3>University Staff</h3>
                <p>Registrar and administrative staff can log in using their
                   institutional email addresses.</p>
            </div>
        </div>
    </main>

    <%@ include file="/includes/footer.jsp" %>

</body>
</html>
