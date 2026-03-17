package business;

import java.io.Serializable;
import java.sql.Date;

/**
 * Business object (JavaBean) for a student admission application.
 * Follows Murach Chapter 4 JavaBeans pattern:
 *  - Implements Serializable (for session storage)
 *  - Default no-arg constructor
 *  - Private fields with public getters/setters
 */
public class Application implements Serializable {

    // ── Personal Information ──────────────────────────────────────────────────
    private int    id;
    private String firstName;
    private String lastName;
    private String email;
    private String phone;
    private String gender;
    private Date   dateOfBirth;
    private String nationalId;
    private String nationality;

    // ── Academic Information ──────────────────────────────────────────────────
    private String programApplied;   // e.g. "Computer Science"
    private String faculty;          // e.g. "Science & Technology"
    private String previousSchool;
    private String yearOfCompletion;
    private String meanGrade;        // e.g. "A", "B+", "C"

    // ── Application Meta ──────────────────────────────────────────────────────
    private String status;           // "Pending", "Under Review", "Accepted", "Rejected"
    private String applicantEmail;   // FK → users.email
    private String submittedAt;

    // ── Default constructor (required for JavaBeans / JSTL) ──────────────────
    public Application() {
        this.status        = "Pending";
        this.nationality   = "Kenyan";
        this.firstName     = "";
        this.lastName      = "";
        this.email         = "";
        this.phone         = "";
        this.gender        = "";
        this.nationalId    = "";
        this.programApplied = "";
        this.faculty       = "";
        this.previousSchool = "";
        this.yearOfCompletion = "";
        this.meanGrade     = "";
        this.applicantEmail = "";
    }

    // ── Getters and Setters ───────────────────────────────────────────────────
    public int    getId()                        { return id; }
    public void   setId(int id)                  { this.id = id; }

    public String getFirstName()                 { return firstName; }
    public void   setFirstName(String v)         { this.firstName = v; }

    public String getLastName()                  { return lastName; }
    public void   setLastName(String v)          { this.lastName = v; }

    public String getEmail()                     { return email; }
    public void   setEmail(String v)             { this.email = v; }

    public String getPhone()                     { return phone; }
    public void   setPhone(String v)             { this.phone = v; }

    public String getGender()                    { return gender; }
    public void   setGender(String v)            { this.gender = v; }

    public Date   getDateOfBirth()               { return dateOfBirth; }
    public void   setDateOfBirth(Date v)         { this.dateOfBirth = v; }

    public String getNationalId()                { return nationalId; }
    public void   setNationalId(String v)        { this.nationalId = v; }

    public String getNationality()               { return nationality; }
    public void   setNationality(String v)       { this.nationality = v; }

    public String getProgramApplied()            { return programApplied; }
    public void   setProgramApplied(String v)    { this.programApplied = v; }

    public String getFaculty()                   { return faculty; }
    public void   setFaculty(String v)           { this.faculty = v; }

    public String getPreviousSchool()            { return previousSchool; }
    public void   setPreviousSchool(String v)    { this.previousSchool = v; }

    public String getYearOfCompletion()          { return yearOfCompletion; }
    public void   setYearOfCompletion(String v)  { this.yearOfCompletion = v; }

    public String getMeanGrade()                 { return meanGrade; }
    public void   setMeanGrade(String v)         { this.meanGrade = v; }

    public String getStatus()                    { return status; }
    public void   setStatus(String v)            { this.status = v; }

    public String getApplicantEmail()            { return applicantEmail; }
    public void   setApplicantEmail(String v)    { this.applicantEmail = v; }

    public String getSubmittedAt()               { return submittedAt; }
    public void   setSubmittedAt(String v)       { this.submittedAt = v; }

    // ── Utility ───────────────────────────────────────────────────────────────
    public String getFullName() {
        return firstName + " " + lastName;
    }
}