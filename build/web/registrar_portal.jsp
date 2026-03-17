<%--
    Document   : registrar_portal.jsp
    Description: Registrar portal — loaded via RegistrarServlet
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    business.User sessionUser = (business.User) session.getAttribute("user");
    if (sessionUser == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    if (!sessionUser.getRole().equals("registrar") &&
        !sessionUser.getRole().equals("admin")) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registrar Portal - University Admission System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/styles/main.css"/>
</head>
<body>
    <%@ include file="/includes/header.jsp" %>
    <main>
        <div class="portal-wrapper">

            <div class="welcome-banner">
                <div>
                    <h2>&#128203; Registrar Portal</h2>
                    <p>Welcome, <%= sessionUser.getFirstName() %> <%= sessionUser.getLastName() %> &mdash; Manage student applications below.</p>
                </div>
                <div class="banner-right">
                    <span class="role-badge"><%= sessionUser.getRole().toUpperCase() %></span>
                    <a href="${pageContext.request.contextPath}/login?action=logout" class="logout-btn">Sign Out</a>
                </div>
            </div>

            <div class="stats-grid">
                <div class="stat-card orange">
                    <div class="stat-label">Pending Review</div>
                    <div class="stat-value">${pending}</div>
                    <div class="stat-sub">Requires action</div>
                </div>
                <div class="stat-card blue">
                    <div class="stat-label">Under Review</div>
                    <div class="stat-value">${review}</div>
                    <div class="stat-sub">In progress</div>
                </div>
                <div class="stat-card green">
                    <div class="stat-label">Accepted</div>
                    <div class="stat-value">${accepted}</div>
                    <div class="stat-sub">This cycle</div>
                </div>
                <div class="stat-card red">
                    <div class="stat-label">Rejected</div>
                    <div class="stat-value">${rejected}</div>
                    <div class="stat-sub">This cycle</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Total Applications</div>
                    <div class="stat-value">${total}</div>
                    <div class="stat-sub">2026 intake</div>
                </div>
            </div>

            <div class="portal-grid">
                <div>
                    <div class="panel">
                        <div class="panel-header">
                            <h3>&#128203; All Applications</h3>
                            <span style="font-size:0.82rem;color:#888;">${total} total</span>
                        </div>
                        <div class="panel-body" style="padding:0;">
                            <c:choose>
                                <c:when test="${empty applications}">
                                    <div style="padding:2rem;text-align:center;color:#888;">
                                        No applications submitted yet.
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <table class="app-table">
                                        <thead>
                                            <tr>
                                                <th>Applicant</th>
                                                <th>Program</th>
                                                <th>Faculty</th>
                                                <th>Grade</th>
                                                <th>Submitted</th>
                                                <th>Status</th>
                                                <th>Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                        <c:forEach var="app" items="${applications}">
                                            <tr>
                                                <td>
                                                    <strong><c:out value="${app.firstName}"/> <c:out value="${app.lastName}"/></strong><br>
                                                    <span style="font-size:0.78rem;color:#999;"><c:out value="${app.applicantEmail}"/></span>
                                                </td>
                                                <td><c:out value="${app.programApplied}"/></td>
                                                <td><c:out value="${app.faculty}"/></td>
                                                <td><c:out value="${app.meanGrade}"/></td>
                                                <td style="font-size:0.82rem;"><c:out value="${app.submittedAt}"/></td>
                                                <td>
                                                    <span class="badge <c:choose><c:when test="${app.status == 'Pending'}">badge-pending</c:when><c:when test="${app.status == 'Under Review'}">badge-review</c:when><c:when test="${app.status == 'Accepted'}">badge-accepted</c:when><c:otherwise>badge-rejected</c:otherwise></c:choose>">
                                                        <c:out value="${app.status}"/>
                                                    </span>
                                                </td>
                                                <td>
                                                    <c:if test="${app.status == 'Pending'}">
                                                        <form method="post" action="${pageContext.request.contextPath}/registrar" style="display:inline;">
                                                            <input type="hidden" name="action" value="updateStatus"/>
                                                            <input type="hidden" name="applicationId" value="${app.id}"/>
                                                            <input type="hidden" name="newStatus" value="Under Review"/>
                                                            <button type="submit" class="btn-sm btn-view">Review</button>
                                                        </form>
                                                    </c:if>
                                                    <c:if test="${app.status != 'Accepted' && app.status != 'Rejected'}">
                                                        <form method="post" action="${pageContext.request.contextPath}/registrar" style="display:inline;">
                                                            <input type="hidden" name="action" value="updateStatus"/>
                                                            <input type="hidden" name="applicationId" value="${app.id}"/>
                                                            <input type="hidden" name="newStatus" value="Accepted"/>
                                                            <button type="submit" class="btn-sm btn-approve" onclick="return confirm('Accept this application?')">Accept</button>
                                                        </form>
                                                        <form method="post" action="${pageContext.request.contextPath}/registrar" style="display:inline;">
                                                            <input type="hidden" name="action" value="updateStatus"/>
                                                            <input type="hidden" name="applicationId" value="${app.id}"/>
                                                            <input type="hidden" name="newStatus" value="Rejected"/>
                                                            <button type="submit" class="btn-sm btn-reject" onclick="return confirm('Reject this application?')">Reject</button>
                                                        </form>
                                                    </c:if>
                                                    <c:if test="${app.status == 'Accepted' || app.status == 'Rejected'}">
                                                        <span style="font-size:0.78rem;color:#aaa;">Decision made</span>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                        </tbody>
                                    </table>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>

                <div>
                    <div class="panel" style="margin-bottom:1.5rem;">
                        <div class="panel-header"><h3>&#9889; Quick Actions</h3></div>
                        <div class="panel-body">
                            <div class="action-grid">
                                <a href="${pageContext.request.contextPath}/registrar" class="action-btn">
                                    <span class="action-icon">&#128203;</span>
                                    <span class="action-label">Refresh Portal</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/programs.jsp" class="action-btn">
                                    <span class="action-icon">&#127979;</span>
                                    <span class="action-label">Programs</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/contact.jsp" class="action-btn">
                                    <span class="action-icon">&#128172;</span>
                                    <span class="action-label">Contact</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/login?action=logout" class="action-btn">
                                    <span class="action-icon">&#128274;</span>
                                    <span class="action-label">Sign Out</span>
                                </a>
                            </div>
                        </div>
                    </div>

                    <div class="panel" style="margin-bottom:1.5rem;">
                        <div class="panel-header"><h3>&#128200; 2026 Intake Summary</h3></div>
                        <div class="panel-body">
                            <div class="summary-row"><span class="summary-key">Total Applications</span><span class="summary-val">${total}</span></div>
                            <div class="summary-row"><span class="summary-key">Accepted</span><span class="summary-val" style="color:#155724;">${accepted}</span></div>
                            <div class="summary-row"><span class="summary-key">Rejected</span><span class="summary-val" style="color:#721c24;">${rejected}</span></div>
                            <div class="summary-row"><span class="summary-key">Pending</span><span class="summary-val" style="color:#856404;">${pending}</span></div>
                            <div class="summary-row"><span class="summary-key">Under Review</span><span class="summary-val" style="color:#004085;">${review}</span></div>
                            <div class="summary-row">
                                <span class="summary-key">Acceptance Rate</span>
                                <span class="summary-val">
                                    <c:choose>
                                        <c:when test="${total > 0}">${Math.round((accepted * 100.0) / total)}%</c:when>
                                        <c:otherwise>0%</c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                        </div>
                    </div>

                    <div class="panel">
                        <div class="panel-header"><h3>&#128276; Info</h3></div>
                        <div class="panel-body" style="font-size:0.88rem;color:#555;line-height:1.8;">
                            <p>&#128336; Deadline: Mar 28, 2026</p>
                            <p>&#128197; Decisions by: May 1, 2026</p>
                            <p>&#127979; Semester starts: Sep 1, 2026</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
    <%@ include file="/includes/footer.jsp" %>
</body>
</html>
