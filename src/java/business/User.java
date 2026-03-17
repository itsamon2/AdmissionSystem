package business;

import java.io.Serializable;

/**
 * Business object (JavaBean) for a system user.
 * Follows Murach JavaBeans pattern:
 *  - Implements Serializable (stored in HttpSession)
 *  - Default no-arg constructor
 *  - Private fields with public getters/setters
 *
 * Roles: "applicant", "registrar", "admin"
 */
public class User implements Serializable {

    private String  email;
    private String  password;
    private String  firstName;
    private String  lastName;
    private String  role;
    private boolean loggedIn;

    // ── Default constructor (required for JavaBeans) ──────────────────────────
    public User() {
        this.email     = "";
        this.password  = "";
        this.firstName = "";
        this.lastName  = "";
        this.role      = "";
        this.loggedIn  = false;
    }

    // ── Parameterized constructor ─────────────────────────────────────────────
    public User(String email, String password,
                String firstName, String lastName, String role) {
        this.email     = email;
        this.password  = password;
        this.firstName = firstName;
        this.lastName  = lastName;
        this.role      = role;
        this.loggedIn  = false;
    }

    // ── Getters and Setters ───────────────────────────────────────────────────
    public String  getEmail()                    { return email; }
    public void    setEmail(String email)        { this.email = email; }

    public String  getPassword()                 { return password; }
    public void    setPassword(String password)  { this.password = password; }

    public String  getFirstName()                { return firstName; }
    public void    setFirstName(String firstName){ this.firstName = firstName; }

    public String  getLastName()                 { return lastName; }
    public void    setLastName(String lastName)  { this.lastName = lastName; }

    public String  getRole()                     { return role; }
    public void    setRole(String role)          { this.role = role; }

    public boolean isLoggedIn()                  { return loggedIn; }
    public void    setLoggedIn(boolean loggedIn) { this.loggedIn = loggedIn; }

    // ── Utility ───────────────────────────────────────────────────────────────
    public String getFullName() {
        return firstName + " " + lastName;
    }
}