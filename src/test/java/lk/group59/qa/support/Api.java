package lk.group59.qa.support;

import static io.restassured.RestAssured.given;

import io.restassured.response.Response;
import io.restassured.specification.RequestSpecification;
import java.util.Map;

/** Sends requests to the app's API with REST Assured. */
public final class Api {

    /** Password of every Client account created by the tests. */
    public static final String CLIENT_PASSWORD = "Client@123";

    private Api() { }

    /** token and body may be null. The path is sent exactly as written, so write % as %25. */
    public static Response send(String method, String path, String token, Object body) {
        RequestSpecification request = given().baseUri(Config.get("base.url")).urlEncodingEnabled(false);
        if (token != null) {
            request.header("Authorization", "Bearer " + token);
        }
        if (body != null) {
            request.contentType("application/json").body(body);
        }
        return request.request(method, path);
    }

    public static String adminToken() {
        return login("/api/admin/auth/login", "admin", passwordOf("admin"));
    }

    public static String clientToken(String username) {
        return login("/api/client/public/auth/login", username, passwordOf(username));
    }

    public static String passwordOf(String username) {
        return switch (username) {
            case "admin" -> "Admin@123";
            case "user" -> "User@123";
            default -> CLIENT_PASSWORD;
        };
    }

    /** BUG-003: an account registered without the X-Requested-With header can never log in. */
    public static int registerClient(String username, String email) {
        return given().baseUri(Config.get("base.url"))
                .header("X-Requested-With", "XMLHttpRequest")
                .contentType("application/json")
                .body(Map.of("fullName", "Test " + username, "email", email, "username", username,
                        "password", CLIENT_PASSWORD, "confirmPassword", CLIENT_PASSWORD))
                .post("/api/client/public/auth/register")
                .then().statusCode(201).extract().path("data.id");
    }

    private static String login(String path, String username, String password) {
        return send("POST", path, null, Map.of("username", username, "password", password))
                .then().statusCode(200).extract().path("data.token");
    }
}
