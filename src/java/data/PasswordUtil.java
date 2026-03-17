package data;

import java.security.SecureRandom;

/**
 * Utility class for password generation.
 * Generates a random 10-character password containing
 * uppercase, lowercase, digits and special characters.
 */
public class PasswordUtil {

    private static final String UPPER   = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    private static final String LOWER   = "abcdefghijklmnopqrstuvwxyz";
    private static final String DIGITS  = "0123456789";
    private static final String SPECIAL = "@#$!";
    private static final String ALL     = UPPER + LOWER + DIGITS + SPECIAL;

    private static final SecureRandom random = new SecureRandom();

    /**
     * Generates a random 10-character password.
     * Guarantees at least one uppercase, one lowercase,
     * one digit and one special character.
     */
    public static String generate() {
        char[] password = new char[10];

        // Guarantee at least one of each type
        password[0] = UPPER.charAt(random.nextInt(UPPER.length()));
        password[1] = LOWER.charAt(random.nextInt(LOWER.length()));
        password[2] = DIGITS.charAt(random.nextInt(DIGITS.length()));
        password[3] = SPECIAL.charAt(random.nextInt(SPECIAL.length()));

        // Fill the rest randomly
        for (int i = 4; i < 10; i++) {
            password[i] = ALL.charAt(random.nextInt(ALL.length()));
        }

        // Shuffle to avoid predictable pattern
        for (int i = 9; i > 0; i--) {
            int j = random.nextInt(i + 1);
            char tmp = password[i];
            password[i] = password[j];
            password[j] = tmp;
        }

        return new String(password);
    }
}