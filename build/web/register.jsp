<%--
    Document   : register.jsp
    Description: New user registration form
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Read and clear the success message from session if redirected here --%>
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
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account - University Admission System</title>
   <link rel="stylesheet" href="${pageContext.request.contextPath}/styles/main.css" type="text/css"/>
  
</head>
<body>
    <%@ include file="/includes/header.jsp" %>

    <main>
        <div class="register-container">
            <h2>Create Account</h2>
            <p class="subtitle">Register to start your admission application</p>

            <%-- Error message from servlet --%>
            <c:if test="${not empty errorMessage}">
                <div class="error-message">
                    &#9888; <c:out value="${errorMessage}"/>
                </div>
            </c:if>

            <%-- Success message (e.g. after email verification in future) --%>
            <c:if test="${not empty successMessage}">
                <div class="success-message">
                    &#10003; <c:out value="${successMessage}"/>
                </div>
            </c:if>

            <%-- Registration form — posts to /register servlet --%>
            <form action="register" method="post">

                <div class="form-row">
                    <div class="form-group">
                        <label for="firstName">First Name *</label>
                        <input type="text" id="firstName" name="firstName"
                               value="<c:out value='${firstName}'/>"
                               placeholder="e.g. Alice" required>
                    </div>
                    <div class="form-group">
                        <label for="lastName">Last Name *</label>
                        <input type="text" id="lastName" name="lastName"
                               value="<c:out value='${lastName}'/>"
                               placeholder="e.g. Mwangi" required>
                    </div>
                </div>

                <div class="form-group">
                    <label for="email">Email Address *</label>
                    <input type="email" id="email" name="email"
                           value="<c:out value='${email}'/>"
                           placeholder="you@example.com" required>
                </div>

                <div class="form-group">
                    <label for="password">Password *</label>
                    <input type="password" id="password" name="password"
                           placeholder="At least 6 characters" required>
                    <div class="password-hint">Minimum 6 characters</div>
                </div>

                <div class="form-group">
                    <label for="confirmPassword">Confirm Password *</label>
                    <input type="password" id="confirmPassword"
                           name="confirmPassword"
                           placeholder="Re-enter your password" required>
                </div>

                <button type="submit" class="btn-register">
                    Create Account
                </button>

                <hr class="divider">

                <div class="form-links">
                    Already have an account? <a href="index.jsp">Sign in here</a>
                </div>

            </form>
        </div>
    </main>

    <%@ include file="/includes/footer.jsp" %>

    <script>
        // Client-side password match check before submit
        document.querySelector("form").addEventListener("submit", function(e) {
            const pw  = document.getElementById("password").value;
            const cpw = document.getElementById("confirmPassword").value;
            if (pw !== cpw) {
                e.preventDefault();
                alert("Passwords do not match. Please try again.");
                document.getElementById("confirmPassword").focus();
            }
        });
    </script>
</body>
</html>
