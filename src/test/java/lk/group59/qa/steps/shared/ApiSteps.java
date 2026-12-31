package lk.group59.qa.steps.shared;

import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import io.restassured.response.Response;
import java.util.Map;
import lk.group59.qa.support.Api;
import lk.group59.qa.support.TestData;

/** Shared steps for API tests. Most API test cases need only these. */
public class ApiSteps {

    private final TestData data;
    private Response response;
    private String savedToken;

    public ApiSteps(TestData data) {
        this.data = data;
    }

    /** Who is Admin, Client (the "user" account) or Guest (no token). */
    @When("{word} sends {word} {string}")
    public void sends(String who, String method, String path) {
        response = Api.send(method, path, tokenOf(who), null);
    }

    @When("{word} sends {word} {string} with body:")
    public void sendsWithBody(String who, String method, String path, String json) {
        response = Api.send(method, path, tokenOf(who), json);
    }

    /** Keeps the token, to test it again after the account is deactivated. */
    @Given("client {string} has logged in through the API")
    public void clientHasLoggedIn(String username) {
        savedToken = Api.clientToken(username);
    }

    @When("the saved token is used to {word} {string}")
    public void savedTokenIsUsed(String method, String path) {
        response = Api.send(method, path, savedToken, null);
    }

    @Then("the status code is {int}")
    public void theStatusCodeIs(int expected) {
        assertThat(response.statusCode()).as("Response: " + response.asString()).isEqualTo(expected);
    }

    /** Each row is a field and its value, such as | data.name | Indoor |. Write null for an empty value. */
    @Then("the response contains:")
    public void theResponseContains(DataTable table) {
        table.asMap().forEach((field, expected) -> {
            Object actual = response.path(field);
            assertThat(String.valueOf(actual)).as(field + " in " + response.asString()).isEqualTo(expected);
        });
    }

    /** For the "absentFields" in our test case document. */
    @Then("the response has no {string} field")
    public void theResponseHasNoField(String field) {
        Map<String, Object> body = response.path("$");
        assertThat(body).doesNotContainKey(field);
    }

    private String tokenOf(String who) {
        return switch (who) {
            case "Admin" -> data.adminToken();
            case "Client" -> Api.clientToken("user");
            case "Guest" -> null;
            default -> throw new IllegalArgumentException("Use Admin, Client or Guest, not " + who);
        };
    }
}
