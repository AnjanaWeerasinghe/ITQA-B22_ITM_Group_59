package lk.group59.qa.steps.m4_users;

import static io.restassured.RestAssured.given;
import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import io.restassured.response.Response;
import java.util.Map;
import lk.group59.qa.support.Api;
import lk.group59.qa.support.Config;
import lk.group59.qa.support.TestData;

/** API steps for the assigned M4 user-management cases. */
public class UserApiSteps {

    private static final int ADMIN_ID = 1;

    private final TestData data;
    private Response response;
    private String savedClientToken;

    public UserApiSteps(TestData data) {
        this.data = data;
    }

    @Given("M4 API client {string} is registered")
    public void clientIsRegistered(String username) {
        data.clientIds.put(username, Api.registerClient(username, username + "@example.com"));
    }

    @Given("M4 API client {string} is inactive")
    public void clientIsInactive(String username) {
        sendUserStatusChange(username, "deactivate");
        assertThat(response.statusCode()).as(response.asString()).isEqualTo(200);
    }

    @Given("M4 API client {string} logs in and is deactivated")
    public void clientLogsInAndIsDeactivated(String username) {
        clientIsRegistered(username);
        savedClientToken = Api.clientToken(username);
        clientIsInactive(username);
    }

    @Given("M4 API client {string} logs in, is deactivated, and reactivated")
    public void clientLogsInIsDeactivatedAndReactivated(String username) {
        clientLogsInAndIsDeactivated(username);
        sendUserStatusChange(username, "activate");
        assertThat(response.statusCode()).as(response.asString()).isEqualTo(200);
    }

    @When("M4 API Admin sends {word} to {string}")
    public void adminSends(String method, String path) {
        response = Api.send(method, path, data.adminToken(), null);
    }

    @When("M4 API Admin deactivates client {string}")
    public void adminDeactivatesClient(String username) {
        sendUserStatusChange(username, "deactivate");
    }

    @When("M4 API Admin activates client {string}")
    public void adminActivatesClient(String username) {
        sendUserStatusChange(username, "activate");
    }

    @When("M4 API Admin activates the seeded Client {string}")
    public void adminActivatesSeededClient(String username) {
        response = Api.send("PATCH", "/api/admin/users/" + seededClientId(username) + "/activate",
                data.adminToken(), null);
    }

    @When("M4 API Admin tries to deactivate the Admin account")
    public void adminTriesToDeactivateAdminAccount() {
        response = Api.send("PATCH", "/api/admin/users/" + ADMIN_ID + "/deactivate", data.adminToken(), null);
    }

    @When("M4 API Admin activates user ID {int}")
    public void adminActivatesUserId(int userId) {
        response = Api.send("PATCH", "/api/admin/users/" + userId + "/activate", data.adminToken(), null);
    }

    @When("M4 API saved client token sends GET to {string}")
    public void savedClientTokenSendsGet(String path) {
        response = Api.send("GET", path, savedClientToken, null);
    }

    @When("M4 API Client token attempts to deactivate client {string}")
    public void clientTokenAttemptsToDeactivateClient(String username) {
        response = Api.send("PATCH", "/api/admin/users/" + clientId(username) + "/deactivate",
                Api.clientToken("user"), null);
    }

    @When("M4 API request with an invalid token sends GET to {string}")
    public void invalidTokenSendsGet(String path) {
        response = Api.send("GET", path, "abc.invalid.token", null);
    }

    @When("M4 API Admin sends DELETE for the seeded Client {string}")
    public void adminSendsDeleteForSeededClient(String username) {
        response = Api.send("DELETE", "/api/admin/users/" + seededClientId(username), data.adminToken(), null);
    }

    @When("M4 API Admin sends a non-JSON POST to {string}")
    public void adminSendsNonJsonPost(String path) {
        response = given().baseUri(Config.get("base.url"))
                .header("Authorization", "Bearer " + data.adminToken())
                .contentType("text/plain")
                .body("name=Indoor")
                .post(path);
    }

    @Then("M4 API response status is {int}")
    public void responseStatusIs(int expectedStatus) {
        assertThat(response.statusCode()).as(response.asString()).isEqualTo(expectedStatus);
    }

    @Then("M4 API response field {string} equals {string}")
    public void responseFieldEquals(String field, String expected) {
        Object actual = response.path(field);
        assertThat(String.valueOf(actual)).as(field + " in " + response.asString()).isEqualTo(expected);
    }

    @Then("M4 API response id matches registered client {string}")
    public void responseIdMatchesRegisteredClient(String username) {
        Object actualId = response.path("data.id");
        assertThat(actualId).isEqualTo(clientId(username));
    }

    @Then("M4 API response has no {string} field")
    public void responseHasNoField(String field) {
        Map<String, Object> body = response.path("$");
        assertThat(body).doesNotContainKey(field);
    }

    private void sendUserStatusChange(String username, String action) {
        response = Api.send("PATCH", "/api/admin/users/" + clientId(username) + "/" + action,
                data.adminToken(), null);
    }

    private int clientId(String username) {
        assertThat(data.clientIds).as("register client \"" + username + "\" first").containsKey(username);
        return data.clientIds.get(username);
    }

    private int seededClientId(String username) {
        Response users = Api.send("GET", "/api/admin/users", data.adminToken(), null)
                .then().statusCode(200).extract().response();
        return users.<Integer>path("data.content.find { it.username == '" + username + "' }.id");
    }
}
