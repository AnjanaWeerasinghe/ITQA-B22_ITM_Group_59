package lk.group59.qa.support;

import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

/** Reads config.properties. A value given on the command line, such as -Dheadless=true, wins. */
public final class Config {

    private static final Properties PROPERTIES = new Properties();

    static {
        try (InputStream file = Config.class.getResourceAsStream("/config.properties")) {
            PROPERTIES.load(file);
        } catch (IOException e) {
            throw new IllegalStateException("Could not read config.properties", e);
        }
    }

    private Config() { }

    public static String get(String key) {
        return System.getProperty(key, PROPERTIES.getProperty(key));
    }
}
