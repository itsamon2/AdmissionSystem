package data;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import java.util.Properties;

public class EmailUtil {

    private static final String SENDER_EMAIL    = "systemadministration82@gmail.com";
    private static final String SENDER_PASSWORD = "jplmklxwgnbvcyvu";
    private static final String SMTP_HOST       = "smtp.gmail.com";
    private static final String SMTP_PORT       = "587";

    public static boolean sendRegistrarWelcome(String toEmail,
                                               String firstName,
                                               String password) {
        String subject = "Your University Admission System Account";
        String body =
            "Dear " + firstName + ",\n\n" +
            "Your registrar account has been created on the " +
            "University Admission System.\n\n" +
            "Your login details are:\n" +
            "  Email    : " + toEmail + "\n" +
            "  Password : " + password + "\n\n" +
            "You can log in at:\n" +
            "  http://localhost:8017/AdmissionSystem/index.jsp\n\n" +
            "Please change your password after your first login.\n\n" +
            "Regards,\n" +
            "University Admissions Office";

        return sendEmail(toEmail, subject, body);
    }

    private static boolean sendEmail(String toEmail,
                                     String subject,
                                     String body) {
        Properties props = new Properties();
        props.put("mail.smtp.auth",            "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host",            SMTP_HOST);
        props.put("mail.smtp.port",            SMTP_PORT);
        props.put("mail.smtp.ssl.trust",       SMTP_HOST);

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(SENDER_EMAIL, SENDER_PASSWORD);
            }
        });

        // ✅ setDebug OUTSIDE getInstance() — correct placement
        session.setDebug(true);

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(SENDER_EMAIL));
            message.setRecipients(Message.RecipientType.TO,
                InternetAddress.parse(toEmail));
            message.setSubject(subject);
            message.setText(body);

            Transport.send(message);
            System.out.println("Email sent successfully to: " + toEmail);
            return true;

        } catch (MessagingException e) {
            System.err.println("EmailUtil: Failed to send email to "
                + toEmail + " — " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
}