package carrental;

import java.net.URI;
import java.net.URLDecoder;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * The one place that opens the database connection.
 *
 * Online (Render): uses the DATABASE_URL environment variable, which holds the
 * connection string copied from Neon.
 * On your own computer: DATABASE_URL is not set, so it uses the same local
 * Derby database as before.
 */
public class DB {

    private static final String LOCAL_URL = "jdbc:derby://localhost:1527/CarRentalDB";
    private static final String LOCAL_USER = "owner";
    private static final String LOCAL_PASSWORD = "owner";

    /** True when the app is using the online Neon database. */
    public static boolean isOnline() {
        return !databaseUrl().isEmpty();
    }

    public static Connection getConnection() throws SQLException {
        String url = databaseUrl();
        try {
            if (!url.isEmpty()) {
                Class.forName("org.postgresql.Driver");
                return connectOnline(url);
            }
            if (System.getenv("REQUIRE_DATABASE_URL") != null) {
                throw new SQLException("DATABASE_URL is not set. Add it under Environment in Render.");
            }
            Class.forName("org.apache.derby.jdbc.ClientDriver");
            return DriverManager.getConnection(LOCAL_URL, LOCAL_USER, LOCAL_PASSWORD);
        } catch (ClassNotFoundException e) {
            throw new SQLException("Database driver not found: " + e.getMessage(), e);
        }
    }

    // Neon gives postgresql://user:password@host/dbname?sslmode=require
    // Java needs the user and password passed separately.
    private static Connection connectOnline(String url) throws SQLException {
        String user;
        String password;
        String jdbcUrl;
        try {
            URI uri = new URI(url);
            String[] login = uri.getRawUserInfo().split(":", 2);
            user = decode(login[0]);
            password = decode(login[1]);
            String port = uri.getPort() > 0 ? ":" + uri.getPort() : "";
            String query = uri.getRawQuery() != null ? uri.getRawQuery() : "sslmode=require";
            query = query.replace("channel_binding=", "channelBinding=");
            jdbcUrl = "jdbc:postgresql://" + uri.getHost() + port + uri.getRawPath() + "?" + query;
        } catch (Exception e) {
            // The original error is left out on purpose: it would contain the password.
            throw new SQLException("DATABASE_URL is not valid. Copy the whole connection string "
                    + "from Neon, starting with postgresql://");
        }
        return DriverManager.getConnection(jdbcUrl, user, password);
    }

    private static String decode(String value) throws Exception {
        return URLDecoder.decode(value.replace("+", "%2B"), "UTF-8");
    }

    private static String databaseUrl() {
        String url = System.getenv("DATABASE_URL");
        return url == null ? "" : url.trim();
    }
}
