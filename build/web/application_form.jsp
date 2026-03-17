<%--
    Document   : application_form.jsp
    Description: Admission application form (View layer)
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Application Form - University Admission System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/styles/main.css"/>
</head>
<body>
    <%@ include file="/includes/header.jsp" %>
    <main>
        <div class="form-wrapper">
            <h1 class="page-title">&#128221; Admission Application</h1>
            <p class="page-subtitle">
                Fill in all sections below. Fields marked
                <span style="color:#dc3545;">*</span> are required.
            </p>

            <div class="progress-bar">
                <div class="prog-step active"><div class="prog-dot">1</div><span class="prog-label">Personal Info</span></div>
                <div class="prog-step active"><div class="prog-dot">2</div><span class="prog-label">Academics</span></div>
                <div class="prog-step active"><div class="prog-dot">3</div><span class="prog-label">Program</span></div>
                <div class="prog-step"><div class="prog-dot">4</div><span class="prog-label">Review</span></div>
                <div class="prog-step"><div class="prog-dot">5</div><span class="prog-label">Decision</span></div>
            </div>

            <c:if test="${not empty errorMessage}">
                <div class="alert alert-error">
                    <span class="alert-icon">&#9888;</span>
                    <span><strong>Please fix the following:</strong>
                        <c:out value="${errorMessage}"/>
                    </span>
                </div>
            </c:if>

            <c:if test="${not empty application.status && application.id > 0}">
                <div class="alert alert-info">
                    <span class="alert-icon">&#8505;</span>
                    <span>You have already submitted an application.
                        Status: <strong><c:out value="${application.status}"/></strong>.
                        You may view but not resubmit.
                    </span>
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/application"
                  method="post" novalidate>
                <input type="hidden" name="action" value="submitApplication">

                <%-- Section 1: Personal Information --%>
                <div class="form-section">
                    <div class="section-header">
                        <span class="section-icon">&#128100;</span>
                        <span class="section-title">Section 1: Personal Information</span>
                    </div>
                    <div class="section-body">
                        <div class="form-row">
                            <div class="form-group">
                                <label>First Name <span class="required">*</span></label>
                                <input type="text" name="firstName"
                                       value="<c:out value='${application.firstName}'/>"
                                       placeholder="e.g. Alice" required>
                            </div>
                            <div class="form-group">
                                <label>Last Name <span class="required">*</span></label>
                                <input type="text" name="lastName"
                                       value="<c:out value='${application.lastName}'/>"
                                       placeholder="e.g. Mwangi" required>
                            </div>
                        </div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>Email Address <span class="required">*</span></label>
                                <input type="email" name="email"
                                       value="<c:out value='${application.email}'/>"
                                       placeholder="applicant@example.com" required>
                            </div>
                            <div class="form-group">
                                <label>Phone Number <span class="required">*</span></label>
                                <input type="tel" name="phone"
                                       value="<c:out value='${application.phone}'/>"
                                       placeholder="+254 7XX XXX XXX" required>
                            </div>
                        </div>
                        <div class="form-row three">
                            <div class="form-group">
                                <label>Gender <span class="required">*</span></label>
                                <select name="gender" required>
                                    <option value="">-- Select --</option>
                                    <option value="Male"   <c:if test="${application.gender == 'Male'}">selected</c:if>>Male</option>
                                    <option value="Female" <c:if test="${application.gender == 'Female'}">selected</c:if>>Female</option>
                                    <option value="Other"  <c:if test="${application.gender == 'Other'}">selected</c:if>>Other</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Date of Birth <span class="required">*</span></label>
                                <input type="date" name="dateOfBirth"
                                       value="<c:out value='${application.dateOfBirth}'/>"
                                       required>
                            </div>
                            <div class="form-group">
                                <label>Nationality <span class="required">*</span></label>
                                <input type="text" name="nationality"
                                       value="<c:out value='${application.nationality}'/>"
                                       placeholder="e.g. Kenyan" required>
                            </div>
                        </div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>National ID / Passport No. <span class="required">*</span></label>
                                <input type="text" name="nationalId"
                                       value="<c:out value='${application.nationalId}'/>"
                                       placeholder="ID or Passport number" required>
                            </div>
                        </div>
                    </div>
                </div>

                <%-- Section 2: Academic Background --%>
                <div class="form-section">
                    <div class="section-header">
                        <span class="section-icon">&#127979;</span>
                        <span class="section-title">Section 2: Academic Background</span>
                    </div>
                    <div class="section-body">
                        <div class="form-row">
                            <div class="form-group">
                                <label>Previous School / Institution <span class="required">*</span></label>
                                <input type="text" name="previousSchool"
                                       value="<c:out value='${application.previousSchool}'/>"
                                       placeholder="e.g. Nairobi School" required>
                            </div>
                            <div class="form-group">
                                <label>Year of Completion <span class="required">*</span></label>
                                <select name="yearOfCompletion" required>
                                    <option value="">-- Select Year --</option>
                                    <c:forEach var="yr" begin="2015" end="2026">
                                        <option value="${yr}"
                                            <c:if test="${application.yearOfCompletion == yr}">selected</c:if>>
                                            ${yr}
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>KCSE Mean Grade <span class="required">*</span></label>
                                <select name="meanGrade" required>
                                    <option value="">-- Select Grade --</option>
                                    <c:forEach var="g" items="${['A','A-','B+','B','B-','C+','C','C-','D+','D','D-','E']}">
                                        <option value="${g}"
                                            <c:if test="${application.meanGrade == g}">selected</c:if>>
                                            ${g}
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>

                <%-- Section 3: Program Selection --%>
                <div class="form-section">
                    <div class="section-header">
                        <span class="section-icon">&#128203;</span>
                        <span class="section-title">Section 3: Program Selection</span>
                    </div>
                    <div class="section-body">
                        <div class="form-row">
                            <div class="form-group">
                                <label>Faculty <span class="required">*</span></label>
                                <select name="faculty" id="facultySelect" required
                                        onchange="filterPrograms()">
                                    <option value="">-- Select Faculty --</option>
                                    <option value="Science and Technology"       <c:if test="${application.faculty == 'Science and Technology'}">selected</c:if>>Science and Technology</option>
                                    <option value="Business and Economics"       <c:if test="${application.faculty == 'Business and Economics'}">selected</c:if>>Business and Economics</option>
                                    <option value="Health Sciences"              <c:if test="${application.faculty == 'Health Sciences'}">selected</c:if>>Health Sciences</option>
                                    <option value="Law"                          <c:if test="${application.faculty == 'Law'}">selected</c:if>>Law</option>
                                    <option value="Arts and Social Sciences"     <c:if test="${application.faculty == 'Arts and Social Sciences'}">selected</c:if>>Arts and Social Sciences</option>
                                    <option value="Engineering"                  <c:if test="${application.faculty == 'Engineering'}">selected</c:if>>Engineering</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Program Applied For <span class="required">*</span></label>
                                <select name="programApplied" id="programSelect" required>
                                    <option value="">-- Select Program --</option>
                                    <c:if test="${not empty application.programApplied}">
                                        <option value="<c:out value='${application.programApplied}'/>" selected>
                                            <c:out value="${application.programApplied}"/>
                                        </option>
                                    </c:if>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="form-actions">
                    <%-- ✅ Back button goes through /dashboard servlet --%>
                    <a href="${pageContext.request.contextPath}/dashboard"
                       class="btn-back">&#8592; Back to Dashboard</a>
                    <button type="submit" class="btn-submit">
                        Submit Application &rarr;
                    </button>
                </div>
            </form>
        </div>
    </main>
    <%@ include file="/includes/footer.jsp" %>

    <script>
        const programs = {
            "Science and Technology":   ["Computer Science","Information Technology","Mathematics","Physics","Chemistry","Statistics"],
            "Business and Economics":   ["Business Administration","Economics","Accounting","Finance","Marketing","Human Resource Management"],
            "Health Sciences":          ["Medicine and Surgery","Nursing","Pharmacy","Public Health","Nutrition and Dietetics"],
            "Law":                      ["Law (LLB)"],
            "Arts and Social Sciences": ["Education","Sociology","Political Science","Communication","Psychology","History"],
            "Engineering":              ["Civil Engineering","Mechanical Engineering","Electrical Engineering","Chemical Engineering","Architecture"]
        };
        const savedProgram = "<c:out value='${application.programApplied}'/>";

        function filterPrograms() {
            const faculty = document.getElementById("facultySelect").value;
            const sel     = document.getElementById("programSelect");
            sel.innerHTML = '<option value="">-- Select Program --</option>';
            if (faculty && programs[faculty]) {
                programs[faculty].forEach(p => {
                    const opt = document.createElement("option");
                    opt.value = p;
                    opt.textContent = p;
                    if (p === savedProgram) opt.selected = true;
                    sel.appendChild(opt);
                });
            }
        }
        window.addEventListener("DOMContentLoaded", function() {
            const savedFaculty = "<c:out value='${application.faculty}'/>";
            if (savedFaculty) {
                document.getElementById("facultySelect").value = savedFaculty;
                filterPrograms();
            }
        });
    </script>
</body>
</html>
