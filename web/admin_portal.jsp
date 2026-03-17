<%--
    Document   : admin_portal.jsp
    Description: Admin portal — manage users, create registrars, view system stats
                 Always loaded via AdminServlet.
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    business.User sessionUser = (business.User) session.getAttribute("user");
    if (sessionUser == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    if (!sessionUser.getRole().equals("admin")) {
        response.sendRedirect(request.getContextPath() + "/registrar");
        return;
    }
    String successMsg = (String) session.getAttribute("successMessage");
    if (successMsg != null) {
        session.removeAttribute("successMessage");
        request.setAttribute("successMessage", successMsg);
    }
    String activeTab = (String) request.getAttribute("tab");
    if (activeTab == null) activeTab = "users";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Portal - University Admission System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/styles/main.css"/>
    <style>
        .tab-bar {
            display: flex;
            gap: 0.5rem;
            margin-bottom: 1.5rem;
            border-bottom: 2px solid #e0e0e0;
        }
        .tab-btn {
            padding: 0.6rem 1.4rem;
            border: none;
            background: none;
            font-size: 0.92rem;
            font-weight: 600;
            color: #666;
            cursor: pointer;
            border-bottom: 3px solid transparent;
            margin-bottom: -2px;
            transition: all 0.2s;
        }
        .tab-btn.active { color: #003366; border-bottom-color: #003366; }
        .tab-btn:hover  { color: #003366; }
        .tab-content    { display: none; }
        .tab-content.active { display: block; }
        .create-form-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
            padding: 2rem;
            max-width: 560px;
        }
        .form-group { margin-bottom: 1.2rem; }
        .form-group label {
            display: block;
            font-size: 0.85rem;
            font-weight: 600;
            color: #555;
            margin-bottom: 0.4rem;
        }
        .form-group input {
            width: 100%;
            padding: 0.65rem 0.85rem;
            border: 1.5px solid #ddd;
            border-radius: 4px;
            font-size: 0.92rem;
            box-sizing: border-box;
        }
        .form-group input:focus {
            outline: none;
            border-color: #003366;
            box-shadow: 0 0 0 3px rgba(0,51,102,0.1);
        }
        .form-row-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; }
        .btn-create {
            background: #003366;
            color: white;
            border: none;
            padding: 0.75rem 2rem;
            border-radius: 4px;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            transition: background 0.2s;
        }
        .btn-create:hover { background: #004080; }
        .btn-delete {
            background: #f8d7da;
            color: #721c24;
            border: none;
            padding: 0.3rem 0.7rem;
            border-radius: 4px;
            font-size: 0.78rem;
            font-weight: 600;
            cursor: pointer;
        }
        .btn-delete:hover { opacity: 0.75; }
        .alert-success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
            padding: 0.9rem 1.2rem;
            border-radius: 6px;
            margin-bottom: 1.2rem;
            font-size: 0.88rem;
            line-height: 1.6;
        }
        .alert-error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
            padding: 0.9rem 1.2rem;
            border-radius: 6px;
            margin-bottom: 1.2rem;
            font-size: 0.88rem;
        }
        .info-note {
            background: #e8f4fd;
            border: 1px solid #b8daff;
            border-radius: 6px;
            padding: 0.9rem 1.1rem;
            margin-bottom: 1.2rem;
            font-size: 0.88rem;
            color: #004085;
        }
    </style>
</head>
<body>
    <%@ include file="/includes/header.jsp" %>
    <main>
        <div class="portal-wrapper">

            <!-- Banner -->
            <div class="welcome-banner"
                 style="background:linear-gradient(135deg,#1a1a2e,#4a1278,#6f42c1);">
                <div>
                    <h2>&#9881; Admin Portal</h2>
                    <p>Welcome, <%= sessionUser.getFirstName() %>
                       <%= sessionUser.getLastName() %>
                       &mdash; System Administration</p>
                </div>
                <div class="banner-right">
                    <span class="role-badge">ADMIN</span>
                    <a href="${pageContext.request.contextPath}/login?action=logout"
                       class="logout-btn">Sign Out</a>
                </div>
            </div>

            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card" style="border-top:4px solid #6f42c1;">
                    <div class="stat-label">Total Users</div>
                    <div class="stat-value">${totalUsers}</div>
                    <div class="stat-sub">In system</div>
                </div>
                <div class="stat-card blue">
                    <div class="stat-label">Registrars</div>
                    <div class="stat-value">${totalRegistrars}</div>
                    <div class="stat-sub">Staff accounts</div>
                </div>
                <div class="stat-card green">
                    <div class="stat-label">Applicants</div>
                    <div class="stat-value">${totalApplicants}</div>
                    <div class="stat-sub">Student accounts</div>
                </div>
                <div class="stat-card orange">
                    <div class="stat-label">Total Applications</div>
                    <div class="stat-value">${totalApps}</div>
                    <div class="stat-sub">2026 intake</div>
                </div>
                <div class="stat-card green">
                    <div class="stat-label">Accepted</div>
                    <div class="stat-value">${accepted}</div>
                    <div class="stat-sub">This cycle</div>
                </div>
                <div class="stat-card red">
                    <div class="stat-label">Pending</div>
                    <div class="stat-value">${pending}</div>
                    <div class="stat-sub">Awaiting review</div>
                </div>
            </div>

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

            <!-- Tab Bar -->
            <div class="tab-bar">
                <button class="tab-btn <%= "users".equals(activeTab) ? "active" : "" %>"
                        onclick="showTab('users', this)">
                    &#128101; All Users
                </button>
                <button class="tab-btn <%= "create".equals(activeTab) ? "active" : "" %>"
                        onclick="showTab('create', this)">
                    &#43; Create Registrar
                </button>
                <button class="tab-btn <%= "applications".equals(activeTab) ? "active" : "" %>"
                        onclick="showTab('applications', this)">
                    &#128203; All Applications
                </button>
            </div>

            <!-- TAB 1: All Users -->
            <div id="tab-users"
                 class="tab-content <%= "users".equals(activeTab) ? "active" : "" %>">
                <div class="panel">
                    <div class="panel-header">
                        <h3>&#128101; All System Users</h3>
                        <span style="font-size:0.82rem;color:#888;">
                            ${totalUsers} total
                        </span>
                    </div>
                    <div class="panel-body" style="padding:0;">
                        <table class="app-table">
                            <thead>
                                <tr>
                                    <th>Name</th>
                                    <th>Email</th>
                                    <th>Role</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                            <c:forEach var="u" items="${allUsers}">
                                <tr>
                                    <td>
                                        <strong>
                                            <c:out value="${u.firstName}"/>
                                            <c:out value="${u.lastName}"/>
                                        </strong>
                                    </td>
                                    <td><c:out value="${u.email}"/></td>
                                    <td>
                                        <span class="badge
                                            <c:choose>
                                                <c:when test="${u.role == 'admin'}">badge-review</c:when>
                                                <c:when test="${u.role == 'registrar'}">badge-pending</c:when>
                                                <c:otherwise>badge-accepted</c:otherwise>
                                            </c:choose>">
                                            <c:out value="${u.role}"/>
                                        </span>
                                    </td>
                                    <td>
                                        <%-- Protect all admin accounts from deletion --%>
                                        <c:choose>
                                            <c:when test="${u.role == 'admin'}">
                                                <span style="font-size:0.78rem;color:#aaa;">
                                                    Protected
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <form method="post"
                                                      action="${pageContext.request.contextPath}/admin"
                                                      style="display:inline;"
                                                      onsubmit="return confirm('Delete user ${u.email}? This will also delete their applications.')">
                                                    <input type="hidden" name="action" value="deleteUser"/>
                                                    <input type="hidden" name="userEmail"
                                                           value="<c:out value='${u.email}'/>"/>
                                                    <button type="submit" class="btn-delete">
                                                        &#128465; Delete
                                                    </button>
                                                </form>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- TAB 2: Create Registrar -->
            <div id="tab-create"
                 class="tab-content <%= "create".equals(activeTab) ? "active" : "" %>">
                <div class="create-form-card">
                    <h3 style="color:#003366;margin-bottom:0.8rem;">
                        &#128100; Create New Registrar Account
                    </h3>
                    <p style="font-size:0.88rem;color:#666;margin-bottom:1.2rem;">
                        Registrar accounts can view all applications and
                        accept or reject them. Only admins can create
                        registrar accounts.
                    </p>

                    <div class="info-note">
                        &#8505; A secure password will be
                        <b>automatically generated</b> and emailed to
                        the registrar. They can change it after first
                        login using Manage Account.
                    </div>

                    <form action="${pageContext.request.contextPath}/admin"
                          method="post">
                        <input type="hidden" name="action" value="createRegistrar"/>

                        <div class="form-row-2">
                            <div class="form-group">
                                <label>First Name *</label>
                                <input type="text" name="firstName"
                                       placeholder="e.g. Mary" required/>
                            </div>
                            <div class="form-group">
                                <label>Last Name *</label>
                                <input type="text" name="lastName"
                                       placeholder="e.g. Wanjiku" required/>
                            </div>
                        </div>

                        <div class="form-group">
                            <label>Institutional Email Address *</label>
                            <input type="email" name="email"
                                   placeholder="registrar@university.ac.ke"
                                   required/>
                        </div>

                        <button type="submit" class="btn-create">
                            Create Registrar &amp; Send Login Details
                        </button>
                    </form>
                </div>
            </div>

            <!-- TAB 3: All Applications -->
            <div id="tab-applications"
                 class="tab-content <%= "applications".equals(activeTab) ? "active" : "" %>">
                <div class="panel">
                    <div class="panel-header">
                        <h3>&#128203; All Applications</h3>
                        <span style="font-size:0.82rem;color:#888;">
                            ${totalApps} total
                        </span>
                    </div>
                    <div class="panel-body" style="padding:0;">
                        <c:choose>
                            <c:when test="${empty allApps}">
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
                                        </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach var="app" items="${allApps}">
                                        <tr>
                                            <td>
                                                <strong>
                                                    <c:out value="${app.firstName}"/>
                                                    <c:out value="${app.lastName}"/>
                                                </strong><br>
                                                <span style="font-size:0.78rem;color:#999;">
                                                    <c:out value="${app.applicantEmail}"/>
                                                </span>
                                            </td>
                                            <td><c:out value="${app.programApplied}"/></td>
                                            <td><c:out value="${app.faculty}"/></td>
                                            <td><c:out value="${app.meanGrade}"/></td>
                                            <td style="font-size:0.82rem;">
                                                <c:out value="${app.submittedAt}"/>
                                            </td>
                                            <td>
                                                <span class="badge
                                                    <c:choose>
                                                        <c:when test="${app.status == 'Pending'}">badge-pending</c:when>
                                                        <c:when test="${app.status == 'Under Review'}">badge-review</c:when>
                                                        <c:when test="${app.status == 'Accepted'}">badge-accepted</c:when>
                                                        <c:otherwise>badge-rejected</c:otherwise>
                                                    </c:choose>">
                                                    <c:out value="${app.status}"/>
                                                </span>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    </tbody>
                                </table>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <!-- Summary below applications table -->
                <div class="panel" style="margin-top:1.5rem;">
                    <div class="panel-header">
                        <h3>&#128200; 2026 Intake Summary</h3>
                    </div>
                    <div class="panel-body">
                        <div class="summary-row">
                            <span class="summary-key">Total Applications</span>
                            <span class="summary-val">${totalApps}</span>
                        </div>
                        <div class="summary-row">
                            <span class="summary-key">Accepted</span>
                            <span class="summary-val" style="color:#155724;">
                                ${accepted}
                            </span>
                        </div>
                        <div class="summary-row">
                            <span class="summary-key">Rejected</span>
                            <span class="summary-val" style="color:#721c24;">
                                ${rejected}
                            </span>
                        </div>
                        <div class="summary-row">
                            <span class="summary-key">Pending</span>
                            <span class="summary-val" style="color:#856404;">
                                ${pending}
                            </span>
                        </div>
                        <div class="summary-row">
                            <span class="summary-key">Under Review</span>
                            <span class="summary-val" style="color:#004085;">
                                ${review}
                            </span>
                        </div>
                        <div class="summary-row">
                            <span class="summary-key">Acceptance Rate</span>
                            <span class="summary-val">
                                <c:choose>
                                    <c:when test="${totalApps > 0}">
                                        <%-- Safe integer division — no Math.round needed --%>
                                        ${accepted * 100 / totalApps}%
                                    </c:when>
                                    <c:otherwise>0%</c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                    </div>
                </div>
            </div>

        </div><%-- end portal-wrapper --%>
    </main>
    <%@ include file="/includes/footer.jsp" %>

    <script>
        function showTab(name, btn) {
            document.querySelectorAll('.tab-content')
                    .forEach(t => t.classList.remove('active'));
            document.querySelectorAll('.tab-btn')
                    .forEach(b => b.classList.remove('active'));
            document.getElementById('tab-' + name).classList.add('active');
            btn.classList.add('active');
        }
    </script>
</body>
</html>
