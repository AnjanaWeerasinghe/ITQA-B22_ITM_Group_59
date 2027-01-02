package lk.group59.qa.steps.m5_catalog;

import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import io.restassured.response.Response;
import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import lk.group59.qa.support.Api;

/** Steps used only by the M5 Registration, Navigation and Plant Catalog API tests. */
public class CatalogApiSteps {

    private Response response;

    @When("Guest sends catalog GET {string} with invalid token {string}")
    public void guestSendsGetWithInvalidToken(String path, String token) {
        response = Api.send("GET", path, token, null);
    }

    @When("Guest sends catalog GET {string}")
    public void guestSendsCatalogGet(String path) {
        response = Api.send("GET", path, null, null);
    }

    @When("Guest sends catalog POST {string} with body:")
    public void guestSendsCatalogPostWithBody(String path, String json) {
        response = Api.send("POST", path, null, json);
    }

    @Then("the catalog API status code is {int}")
    public void theCatalogApiStatusCodeIs(int expected) {
        assertThat(response.statusCode()).as("Response: " + response.asString()).isEqualTo(expected);
    }

    @Then("the catalog API response contains:")
    public void theCatalogApiResponseContains(DataTable table) {
        table.asMap().forEach((field, expected) -> {
            Object actual = response.path(field);
            assertThat(String.valueOf(actual)).as(field + " in " + response.asString()).isEqualTo(expected);
        });
    }

    @Then("the catalog API response has no {string} field at root or in data")
    public void theCatalogApiResponseHasNoFieldAtRootOrInData(String field) {
        Map<String, Object> body = response.path("$");
        assertThat(body).doesNotContainKey(field);
        Object data = body.get("data");
        if (data instanceof Map<?, ?> dataMap) {
            assertThat(dataMap.containsKey(field)).as("data should not contain " + field).isFalse();
        }
    }

    @Then("the catalog API response has a positive integer {string}")
    public void theCatalogApiResponseHasPositiveInteger(String path) {
        Integer value = response.path(path);
        assertThat(value).as(path + " in " + response.asString()).isNotNull().isPositive();
    }

    @Then("the catalog API response field {string} is an ISO 8601 UTC timestamp")
    public void theCatalogApiResponseFieldIsIsoUtc(String path) {
        String value = response.path(path);
        assertThat(value).as(path + " in " + response.asString()).isNotNull().endsWith("Z");
        Instant.parse(value);
    }

    @Then("the catalog API returns {int} plants on this page sorted by name ascending")
    public void theCatalogApiReturnsPlantsSortedByName(int expectedCount) {
        List<String> names = response.path("data.content.name");
        assertThat(names).as("content names in " + response.asString()).hasSize(expectedCount);
        assertThat(names).isSortedAccordingTo(Comparator.comparing(String::toLowerCase));
    }

    @Then("the catalog API plant {string} has:")
    public void theCatalogApiPlantHas(String plantName, DataTable table) {
        Map<String, Object> plant = findPlantByName(plantName);
        table.asMap().forEach((field, expected) -> {
            if ("<hidden>".equals(expected)) {
                assertThat(plant.get(field))
                        .as(field + " for plant " + plantName + " should be absent/null in " + plant)
                        .isNull();
            } else {
                assertThat(String.valueOf(plant.get(field)))
                        .as(field + " for plant " + plantName + " in " + plant)
                        .isEqualTo(expected);
            }
        });
    }

    @Then("the catalog API category {string} has sub-categories:")
    public void theCatalogApiCategoryHasSubCategories(String categoryName, List<String> expectedSubs) {
        List<Map<String, Object>> categories = response.path("data");
        Map<String, Object> category = categories.stream()
                .filter(c -> categoryName.equals(c.get("name")))
                .findFirst()
                .orElseThrow(() -> new AssertionError(
                        "Category '" + categoryName + "' not found in " + response.asString()));
        @SuppressWarnings("unchecked")
        List<Map<String, Object>> subs = (List<Map<String, Object>>) category.get("subCategories");
        List<String> actualSubNames = subs.stream().map(s -> String.valueOf(s.get("name"))).toList();
        assertThat(actualSubNames).containsExactlyElementsOf(expectedSubs);
    }

    private Map<String, Object> findPlantByName(String plantName) {
        List<Map<String, Object>> content = response.path("data.content");
        return content.stream()
                .filter(p -> plantName.equals(p.get("name")))
                .findFirst()
                .orElseThrow(() -> new AssertionError(
                        "Plant '" + plantName + "' not found in " + response.asString()));
    }
}
