<%-- 
    Document   : error.jsp
    Author     : AdmissionSystem
--%>
<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Error - University Admission System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/styles/main.css" type="text/css"/>
</head>
<body>
    <%@ include file="/includes/header.jsp" %>
    
    <main>
        <div class="error-page">
            <div class="error-code">&#9888;</div>
            <h2>Something Went Wrong</h2>
            <p>We encountered an unexpected error while processing your request. 
               Please try again or return to the home page.</p>
            <a href="index.jsp" class="btn-home">Return to Home</a>
            
            <%-- Show error details only if exception exists --%>
            <% if (exception != null) { %>
            <div class="error-details">
                <strong>Error Details:</strong><br>
                <%= exception.getMessage() %>
            </div>
            <% } %>
            
            <%-- Show session/request error message if forwarded --%>
            <% String errMsg = (String) request.getAttribute("errorMessage"); 
               if (errMsg != null && !errMsg.isEmpty()) { %>
            <div class="error-details">
                <strong>Details:</strong> <%= errMsg %>
            </div>
            <% } %>
        </div>
    </main>
    
    <%@ include file="/includes/footer.jsp" %>
</body>
</html>
