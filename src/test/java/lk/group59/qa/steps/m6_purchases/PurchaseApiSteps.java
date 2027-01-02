package lk.group59.qa.steps.m6_purchases;

import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import io.restassured.response.Response;
import java.time.Instant;
import java.util.Map;
import lk.group59.qa.support.Api;

/** Steps used only by M6-API-03, whose id and date are different on every run. */
public class PurchaseApiSteps {

    private Response response;

    @When("Client buys {int} of plant {int} through the purchases API")
    public void clientBuysThroughThePurchasesApi(int quantity, int plantId) {
        response = Api.send("POST", "/api/client/purchases", Api.clientToken("user"),
                Map.of("plantId", plantId, "quantity", quantity));
    }

    @Then("the purchase is created with status {int} and contains:")
    public void thePurchaseIsCreatedWith(int status, Map<String, String> expected) {
        assertThat(response.statusCode()).as("Response: " + response.asString()).isEqualTo(status);
        expected.forEach((field, value) -> assertThat(String.valueOf((Object) response.path(field)))
                .as(field + " in " + response.asString()).isEqualTo(value));
    }

    @Then("the created purchase has a new ID and an ISO 8601 UTC purchase date")
    public void theCreatedPurchaseHasAnIdAndUtcDate() {
        Integer id = response.path("data.id");
        String date = response.path("data.purchaseDate");
        assertThat(id).as("data.id").isNotNull().isPositive();
        assertThat(date).as("data.purchaseDate").isNotNull().endsWith("Z");
        assertThat(Instant.parse(date)).as("data.purchaseDate").isNotNull();
    }
}
