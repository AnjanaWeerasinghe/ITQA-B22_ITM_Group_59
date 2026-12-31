package lk.group59.qa.support;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Statement;

/** Direct access to the TEST database, for things the app itself cannot do. */
public final class Database {

    private Database() { }

    /** Removes all data except the two default accounts. IDs start again from 1. */
    public static void reset() {
        String url = Config.get("db.url");
        if (!url.matches(".*/\\w+_test(\\?.*)?")) {
            throw new IllegalStateException(
                    "Refusing to wipe a database whose name does not end in _test. Check db.url in config.properties: " + url);
        }
        try (Connection connection = connect(); Statement statement = connection.createStatement()) {
            statement.execute("SET FOREIGN_KEY_CHECKS = 0");
            statement.execute("TRUNCATE TABLE sales");
            statement.execute("TRUNCATE TABLE plants");
            statement.execute("TRUNCATE TABLE categories");
            statement.execute("TRUNCATE TABLE revoked_tokens");
            statement.execute("DELETE FROM users WHERE username NOT IN ('admin', 'user')");
            statement.execute("ALTER TABLE users AUTO_INCREMENT = 1");
            statement.execute("UPDATE users SET status = 'ACTIVE' WHERE username = 'user'");
            statement.execute("SET FOREIGN_KEY_CHECKS = 1");
        } catch (SQLException e) {
            throw new IllegalStateException("Could not clean the test database. Is MySQL running?", e);
        }
    }

    /** Runs one INSERT/UPDATE/DELETE. Use ? for values: update("UPDATE plants SET quantity = ? WHERE id = ?", 2, 1). */
    public static void update(String sql, Object... values) {
        try (Connection connection = connect(); PreparedStatement statement = connection.prepareStatement(sql)) {
            for (int i = 0; i < values.length; i++) {
                statement.setObject(i + 1, values[i]);
            }
            statement.executeUpdate();
        } catch (SQLException e) {
            throw new IllegalStateException("Database update failed: " + sql, e);
        }
    }

    private static Connection connect() throws SQLException {
        return DriverManager.getConnection(Config.get("db.url"), Config.get("db.user"), Config.get("db.password"));
    }
}
