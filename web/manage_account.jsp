<%--
    Document   : manage_account.jsp
    Description: Change password page for all roles
                 Always loaded via AccountServlet
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    business.User sessionUser = (business.User) session.getAttribute("user");
    if (sessionUser == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    // Back link based on role
    String backUrl;
    switch (sessionUser.getRole()) {
        case "admin":     backUrl = request.getContextPath() + "/admin";     break;
        case "registrar": backUrl = request.getContextPath() + "/registrar"; break;
        default:          backUrl = request.getContextPath() + "/dashboard"; break;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Account - University Admission System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/styles/main.css"/>

</head>
<body>
    <%@ include file="/includes/header.jsp" %>
    <main>
        <div class="account-wrapper">
            <div class="account-card">

                <!-- Header with avatar -->
                <div class="account-header">
                    <div class="avatar">
                        <%= sessionUser.getFirstName().charAt(0) %><%= sessionUser.getLastName().charAt(0) %>
                    </div>
                    <div>
                        <h2><%= sessionUser.getFullName() %></h2>
                        <p><%= sessionUser.getEmail() %></p>
                    </div>
                </div>

                <div class="account-body">

                    <!-- Messages -->
                    <c:if test="${not empty successMessage}">
                        <div class="alert-success">
                            &#10003; <c:out value="${successMessage}"/>
                        </div>
                    </c:if>
                    <c:if test="${not empty errorMessage}">
                        <div class="alert-error">
                            &#9888; <c:out value="${errorMessage}"/>
                        </div>
                    </c:if>

                    <!-- Account Info -->
                    <div class="section-title">&#128100; Account Information</div>
                    <div class="info-row">
                        <span class="info-key">Full Name</span>
                        <span class="info-val"><%= sessionUser.getFullName() %></span>
                    </div>
                    <div class="info-row">
                        <span class="info-key">Email Address</span>
                        <span class="info-val"><%= sessionUser.getEmail() %></span>
                    </div>
                    <div class="info-row">
                        <span class="info-key">Role</span>
                        <span class="info-val">
                            <span class="role-pill role-<%= sessionUser.getRole() %>">
                                <%= sessionUser.getRole() %>
                            </span>
                        </span>
                    </div>

                    <!-- Change Password Form -->
                    <div class="section-title">&#128274; Change Password</div>

                    <form action="${pageContext.request.contextPath}/account"
                          method="post">
                        <input type="hidden" name="action" value="changePassword"/>

                        <div class="form-group">
                            <label>Current Password *</label>
                            <input type="password" name="currentPassword"
                                   placeholder="Enter your current password"
                                   required/>
                        </div>

                        <div class="form-group">
                            <label>New Password *</label>
                            <input type="password" name="newPassword"
                                   id="newPassword"
                                   placeholder="At least 6 characters"
                                   oninput="checkStrength(this.value)"
                                   required/>
                            <div class="strength-bar">
                                <div class="strength-fill" id="strengthFill"></div>
                            </div>
                            <div class="strength-label" id="strengthLabel"></div>
                        </div>

                        <div class="form-group">
                            <label>Confirm New Password *</label>
                            <input type="password" name="confirmPassword"
                                   id="confirmPassword"
                                   placeholder="Re-enter new password"
                                   oninput="checkMatch()"
                                   required/>
                            <div class="password-hint" id="matchHint"></div>
                        </div>

                        <button type="submit" class="btn-change">
                            &#128274; Update Password
                        </button>
                    </form>

                    <a href="<%= backUrl %>" class="btn-back-link">
                        &#8592; Back to Dashboard
                    </a>

                </div>
            </div>
        </div>
    </main>
    <%@ include file="/includes/footer.jsp" %>

    <script>
        function checkStrength(val) {
            var fill  = document.getElementById('strengthFill');
            var label = document.getElementById('strengthLabel');
            var score = 0;
            if (val.length >= 6)  score++;
            if (val.length >= 10) score++;
            if (/[A-Z]/.test(val)) score++;
            if (/[0-9]/.test(val)) score++;
            if (/[@#$!%^&*]/.test(val)) score++;

            var colors = ['#dc3545','#f0ad00','#f0ad00','#28a745','#28a745'];
            var labels = ['Weak','Fair','Fair','Strong','Very Strong'];
            var widths = ['20%','40%','60%','80%','100%'];

            if (val.length === 0) {
                fill.style.width = '0%';
                label.textContent = '';
                label.style.color = '';
            } else {
                var i = Math.min(score, 4);
                fill.style.width      = widths[i];
                fill.style.background = colors[i];
                label.textContent     = labels[i];
                label.style.color     = colors[i];
            }
        }

        function checkMatch() {
            var np   = document.getElementById('newPassword').value;
            var cp   = document.getElementById('confirmPassword').value;
            var hint = document.getElementById('matchHint');
            if (cp.length === 0) {
                hint.textContent = '';
            } else if (np === cp) {
                hint.textContent = '✓ Passwords match';
                hint.style.color = '#28a745';
            } else {
                hint.textContent = '✗ Passwords do not match';
                hint.style.color = '#dc3545';
            }
        }
    </script>
</body>
</html>
