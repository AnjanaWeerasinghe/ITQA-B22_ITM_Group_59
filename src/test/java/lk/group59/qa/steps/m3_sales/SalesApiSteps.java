package lk.group59.qa.steps.m3_sales;

import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import io.restassured.response.Response;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import lk.group59.qa.support.Api;
import lk.group59.qa.support.TestData;

/** Steps used only by the M3 Sales Management and Dashboard API tests. */
public class SalesApiSteps {

    private final TestData data;
    private Response response;

    public SalesApiSteps(TestData data) {
        this.data = data;
    }

    @When("Admin sends sales API {word} {string}")
    public void adminSendsSalesApi(String method, String path) {
        response = Api.send(method, path, data.adminToken(), null);
    }

    @When("Admin sends sales API {word} {string} with body:")
    public void adminSendsSalesApiWithBody(String method, String path, String json) {
        response = Api.send(method, path, data.adminToken(), json);
    }

    @Then("the sales API status code is {int}")
    public void theSalesApiStatusCodeIs(int expected) {
        assertThat(response.statusCode()).as("Response: " + response.asString()).isEqualTo(expected);
    }

    @Then("the sales API response contains:")
    public void theSalesApiResponseContains(DataTable table) {
        table.asMap().forEach((field, expected) -> {
            Object actual = response.path(field);
            if (actual instanceof Number && isNumeric(expected)) {
                assertThat(new BigDecimal(actual.toString()))
                        .as(field + " in " + response.asString())
                        .isEqualByComparingTo(new BigDecimal(expected));
            } else {
                assertThat(String.valueOf(actual))
                        .as(field + " in " + response.asString())
                        .isEqualTo(expected);
            }
        });
    }

    @Then("the sales API response has no {string} field")
    public void theSalesApiResponseHasNoField(String field) {
        Map<String, Object> body = response.path("$");
        assertThat(body).doesNotContainKey(field);
    }

    @Then("the sales API response field {string} is an ISO 8601 UTC timestamp")
    public void theSalesApiResponseFieldIsIsoUtc(String path) {
        String value = response.path(path);
        assertThat(value).as(path + " in " + response.asString()).isNotNull().endsWith("Z");
        Instant.parse(value);
    }

    @Then("the in-stock plants API returns exactly these labels in order:")
    public void theInStockPlantsApiReturnsLabelsInOrder(List<String> expectedLabels) {
        List<String> actualLabels = response.path("data.label");
        assertThat(actualLabels)
                .as("in-stock plant labels in " + response.asString())
                .containsExactlyElementsOf(expectedLabels);
    }

    private static boolean isNumeric(String text) {
        if (text == null || text.isBlank()) {
            return false;
        }
        try {
            new BigDecimal(text);
            return true;
        } catch (NumberFormatException e) {
            return false;
        }
    }
}
