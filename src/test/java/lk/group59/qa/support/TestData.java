package lk.group59.qa.support;

import java.util.HashMap;
import java.util.Map;

/** Remembers what the current scenario created, so steps can use names instead of IDs. */
public class TestData {

    public final Map<String, Integer> categoryIds = new HashMap<>();
    public final Map<String, Integer> plantIds = new HashMap<>();
    public final Map<String, Integer> clientIds = new HashMap<>();

    private String adminToken;

    public String adminToken() {
        if (adminToken == null) {
            adminToken = Api.adminToken();
        }
        return adminToken;
    }
}
