<%--
    Document   : applicant_dashboard.jsp
    Description: Applicant dashboard — always loaded via DashboardServlet
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    business.User sessionUser = (business.User) session.getAttribute("user");
    if (sessionUser == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Dashboard - University Admission System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/styles/main.css"/>
</head>
<body>
    <%@ include file="/includes/header.jsp" %>
    <main>
        <div class="dashboard-wrapper">

            <div class="welcome-banner">
                <div>
                    <h2>Welcome back, <%= sessionUser.getFirstName() %> <%= sessionUser.getLastName() %> &#128075;</h2>
                    <p>University Admission Portal &mdash; Applicant Dashboard</p>
                </div>
                <a href="${pageContext.request.contextPath}/login?action=logout" class="logout-btn">Sign Out</a>
            </div>

            <div class="stats-grid">
                <div class="stat-card status-pending">
                    <span class="stat-label">Application Status</span>
                    <span class="stat-value" style="font-size:1rem;padding-top:0.4rem;">
                        <c:choose>
                            <c:when test="${not empty application}">
                                <span class="badge badge-${application.status == 'Pending' ? 'pending' : application.status == 'Under Review' ? 'review' : application.status == 'Accepted' ? 'accepted' : 'rejected'}">
                                    <c:out value="${application.status}"/>
                                </span>
                            </c:when>
                            <c:otherwise><span class="badge badge-pending">Not Submitted</span></c:otherwise>
                        </c:choose>
                    </span>
                </div>
                <div class="stat-card">
                    <span class="stat-label">Program Applied</span>
                    <span class="stat-value" style="font-size:1rem;padding-top:0.4rem;">
                        <c:choose>
                            <c:when test="${not empty application}"><c:out value="${application.programApplied}"/></c:when>
                            <c:otherwise>—</c:otherwise>
                        </c:choose>
                    </span>
                </div>
                <div class="stat-card">
                    <span class="stat-label">Faculty</span>
                    <span class="stat-value" style="font-size:1rem;padding-top:0.4rem;">
                        <c:choose>
                            <c:when test="${not empty application}"><c:out value="${application.faculty}"/></c:when>
                            <c:otherwise>—</c:otherwise>
                        </c:choose>
                    </span>
                </div>
                <div class="stat-card">
                    <span class="stat-label">Submitted On</span>
                    <span class="stat-value" style="font-size:0.85rem;padding-top:0.4rem;">
                        <c:choose>
                            <c:when test="${not empty application && not empty application.submittedAt}"><c:out value="${application.submittedAt}"/></c:when>
                            <c:otherwise>—</c:otherwise>
                        </c:choose>
                    </span>
                </div>
            </div>

            <div class="dashboard-grid">
                <div>
                    <div class="panel" style="margin-bottom:1.5rem;">
                        <div class="panel-header"><h3>&#128203; Application Progress</h3></div>
                        <div class="panel-body">
                            <c:choose>
                                <c:when test="${empty application}">
                                    <div class="notice">
                                        <strong>&#9888; No Application Found</strong>
                                        You have not submitted an application yet.
                                    </div>
                                    <div class="status-tracker">
                                        <div class="tracker-progress" style="width:0%;"></div>
                                        <div class="step active"><div class="step-dot">1</div><span class="step-label">Start Here</span></div>
                                        <div class="step"><div class="step-dot">2</div><span class="step-label">Submit</span></div>
                                        <div class="step"><div class="step-dot">3</div><span class="step-label">Review</span></div>
                                        <div class="step"><div class="step-dot">4</div><span class="step-label">Decision</span></div>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/application?action=showForm"
                                       class="btn-submit" style="display:inline-block;text-decoration:none;margin-top:1rem;">
                                        Start My Application &rarr;
                                    </a>
                                </c:when>
                                <c:when test="${application.status == 'Pending'}">
                                    <div class="notice"><strong>&#128336; Awaiting Review</strong> Your application has been received and is awaiting review.</div>
                                    <div class="status-tracker">
                                        <div class="tracker-progress" style="width:33%;"></div>
                                        <div class="step done"><div class="step-dot">&#10003;</div><span class="step-label">Submitted</span></div>
                                        <div class="step active"><div class="step-dot">2</div><span class="step-label">Pending</span></div>
                                        <div class="step"><div class="step-dot">3</div><span class="step-label">Under Review</span></div>
                                        <div class="step"><div class="step-dot">4</div><span class="step-label">Decision</span></div>
                                    </div>
                                </c:when>
                                <c:when test="${application.status == 'Under Review'}">
                                    <div class="notice"><strong>&#128269; Under Review</strong> Your application is being reviewed by the admissions committee.</div>
                                    <div class="status-tracker">
                                        <div class="tracker-progress" style="width:66%;"></div>
                                        <div class="step done"><div class="step-dot">&#10003;</div><span class="step-label">Submitted</span></div>
                                        <div class="step done"><div class="step-dot">&#10003;</div><span class="step-label">Received</span></div>
                                        <div class="step active"><div class="step-dot">3</div><span class="step-label">Under Review</span></div>
                                        <div class="step"><div class="step-dot">4</div><span class="step-label">Decision</span></div>
                                    </div>
                                </c:when>
                                <c:when test="${application.status == 'Accepted'}">
                                    <div style="background:#d4edda;border-left:4px solid #28a745;padding:1rem 1.2rem;border-radius:0 4px 4px 0;margin-bottom:1rem;color:#155724;">
                                        <strong>&#127881; Congratulations! Your application has been accepted!</strong>
                                    </div>
                                    <div class="status-tracker">
                                        <div class="tracker-progress" style="width:100%;"></div>
                                        <div class="step done"><div class="step-dot">&#10003;</div><span class="step-label">Submitted</span></div>
                                        <div class="step done"><div class="step-dot">&#10003;</div><span class="step-label">Reviewed</span></div>
                                        <div class="step done"><div class="step-dot">&#10003;</div><span class="step-label">Processed</span></div>
                                        <div class="step done"><div class="step-dot">&#10003;</div><span class="step-label">Accepted</span></div>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div style="background:#f8d7da;border-left:4px solid #dc3545;padding:1rem 1.2rem;border-radius:0 4px 4px 0;margin-bottom:1rem;color:#721c24;">
                                        <strong>&#128532; Your application was not successful this time.</strong>
                                    </div>
                                    <div class="status-tracker">
                                        <div class="tracker-progress" style="width:100%;background:#dc3545;"></div>
                                        <div class="step done"><div class="step-dot">&#10003;</div><span class="step-label">Submitted</span></div>
                                        <div class="step done"><div class="step-dot">&#10003;</div><span class="step-label">Reviewed</span></div>
                                        <div class="step done"><div class="step-dot">&#10003;</div><span class="step-label">Processed</span></div>
                                        <div class="step"><div class="step-dot">&#10007;</div><span class="step-label">Rejected</span></div>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <c:if test="${not empty application}">
                        <div class="panel" style="margin-bottom:1.5rem;">
                            <div class="panel-header">
                                <h3>&#128196; My Application Details</h3>
                                <a href="${pageContext.request.contextPath}/application?action=showForm" class="btn-sm btn-view">View Form</a>
                            </div>
                            <div class="panel-body">
                                <div class="profile-item"><span class="profile-key">Full Name</span><span class="profile-val"><c:out value="${application.firstName}"/> <c:out value="${application.lastName}"/></span></div>
                                <div class="profile-item"><span class="profile-key">National ID</span><span class="profile-val"><c:out value="${application.nationalId}"/></span></div>
                                <div class="profile-item"><span class="profile-key">Phone</span><span class="profile-val"><c:out value="${application.phone}"/></span></div>
                                <div class="profile-item"><span class="profile-key">Program</span><span class="profile-val"><c:out value="${application.programApplied}"/></span></div>
                                <div class="profile-item"><span class="profile-key">Faculty</span><span class="profile-val"><c:out value="${application.faculty}"/></span></div>
                                <div class="profile-item"><span class="profile-key">Previous School</span><span class="profile-val"><c:out value="${application.previousSchool}"/></span></div>
                                <div class="profile-item"><span class="profile-key">Mean Grade</span><span class="profile-val"><c:out value="${application.meanGrade}"/></span></div>
                            </div>
                        </div>
                    </c:if>

                    <div class="panel">
                        <div class="panel-header"><h3>&#9889; Quick Actions</h3></div>
                        <div class="panel-body">
                            <div class="action-grid">
                                <a href="${pageContext.request.contextPath}/application?action=showForm" class="action-btn">
                                    <span class="action-icon">&#128221;</span>
                                    <span class="action-label"><c:choose><c:when test="${empty application}">Start Application</c:when><c:otherwise>View Application</c:otherwise></c:choose></span>
                                </a>
                                <a href="${pageContext.request.contextPath}/programs.jsp" class="action-btn">
                                    <span class="action-icon">&#127979;</span>
                                    <span class="action-label">Browse Programs</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/contact.jsp" class="action-btn">
                                    <span class="action-icon">&#128172;</span>
                                    <span class="action-label">Contact Registrar</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/account" class="action-btn">
                                    <span class="action-icon">&#128100;</span>
                                    <span class="action-label">Manage Account</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/login?action=logout" class="action-btn">
                                    <span class="action-icon">&#128274;</span>
                                    <span class="action-label">Sign Out</span>
                                </a>
                            </div>
                        </div>
                    </div>
                </div>

                <div>
                    <div class="panel" style="margin-bottom:1.5rem;">
                        <div class="panel-header"><h3>&#128100; My Profile</h3></div>
                        <div class="panel-body">
                            <div class="profile-item"><span class="profile-key">Name</span><span class="profile-val"><%= sessionUser.getFullName() %></span></div>
                            <div class="profile-item"><span class="profile-key">Email</span><span class="profile-val" style="font-size:0.8rem;"><%= sessionUser.getEmail() %></span></div>
                            <div class="profile-item"><span class="profile-key">Role</span><span class="profile-val">Applicant</span></div>
                            <div class="profile-item">
                                <span class="profile-key">Status</span>
                                <span class="profile-val">
                                    <c:choose>
                                        <c:when test="${not empty application}">
                                            <span class="badge badge-${application.status == 'Pending' ? 'pending' : application.status == 'Under Review' ? 'review' : application.status == 'Accepted' ? 'accepted' : 'rejected'}">
                                                <c:out value="${application.status}"/>
                                            </span>
                                        </c:when>
                                        <c:otherwise><span class="badge badge-pending">No Application</span></c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                        </div>
                    </div>

                    <div class="panel" style="margin-bottom:1.5rem;">
                        <div class="panel-header"><h3>&#128197; Important Dates</h3></div>
                        <div class="panel-body">
                            <div class="timeline">
                                <div class="timeline-item"><div class="timeline-date">Mar 28, 2026</div><div class="timeline-text"><strong>Document deadline</strong></div></div>
                                <div class="timeline-item"><div class="timeline-date">Apr 15, 2026</div><div class="timeline-text">Review period ends</div></div>
                                <div class="timeline-item"><div class="timeline-date">May 1, 2026</div><div class="timeline-text">Decisions released</div></div>
                                <div class="timeline-item"><div class="timeline-date">Sep 1, 2026</div><div class="timeline-text">Semester commencement</div></div>
                            </div>
                        </div>
                    </div>

                    <div class="panel">
                        <div class="panel-header"><h3>&#127891; Need Help?</h3></div>
                        <div class="panel-body" style="font-size:0.88rem;color:#555;line-height:1.8;">
                            <p>&#128231; admissions@university.ac.ke</p>
                            <p>&#128222; +254 700 000 000</p>
                            <p>&#128205; Admin Block, Room 101</p>
                            <p style="margin-top:0.8rem;color:#888;">Mon – Fri: 8:00 AM – 5:00 PM</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
    <%@ include file="/includes/footer.jsp" %>
</body>
</html>
