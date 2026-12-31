package lk.group59.qa.steps.shared;

import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import java.util.HashMap;
import java.util.Map;
import lk.group59.qa.support.Api;
import lk.group59.qa.support.Database;
import lk.group59.qa.support.TestData;

/** Shared steps that prepare data. IDs follow the order of the rows, starting from 1. */
public class DataSteps {

    private final TestData data;

    public DataSteps(TestData data) {
        this.data = data;
    }

    /** Columns: name, parent. Leave parent empty for a main category. */
    @Given("these categories exist:")
    public void theseCategoriesExist(DataTable table) {
        for (Map<String, String> row : table.asMaps()) {
            String parent = row.get("parent");
            Map<String, Object> body = new HashMap<>();
            body.put("name", row.get("name"));
            body.put("parentId", parent == null ? null : idOf(data.categoryIds, parent));
            data.categoryIds.put(row.get("name"), create("/api/admin/categories", body));
        }
    }

    /** Columns: name, category, price, quantity. */
    @Given("these plants exist:")
    public void thesePlantsExist(DataTable table) {
        for (Map<String, String> row : table.asMaps()) {
            data.plantIds.put(row.get("name"), create("/api/admin/plants", Map.of(
                    "name", row.get("name"),
                    "categoryId", idOf(data.categoryIds, row.get("category")),
                    "price", row.get("price"),
                    "quantity", row.get("quantity"))));
        }
    }

    @Given("client {string} is registered")
    public void clientIsRegistered(String username) {
        data.clientIds.put(username, Api.registerClient(username, username + "@example.com"));
    }

    @Given("client {string} is inactive")
    public void clientIsInactive(String username) {
        Api.send("PATCH", "/api/admin/users/" + idOf(data.clientIds, username) + "/deactivate", data.adminToken(), null)
                .then().statusCode(200);
    }

    @Given("client {string} bought {int} of {string}")
    public void clientBought(String username, int quantity, String plant) {
        Api.send("POST", "/api/client/purchases", Api.clientToken(username),
                Map.of("plantId", idOf(data.plantIds, plant), "quantity", quantity)).then().statusCode(201);
    }

    @Given("the Admin sold {int} of {string}")
    public void adminSold(int quantity, String plant) {
        create("/api/admin/sales", Map.of("plantId", idOf(data.plantIds, plant), "quantity", quantity));
    }

    /** BUG-001: purchases do not reduce stock, so a precondition may have to set it. */
    @Given("the stock of {string} is set to {int}")
    public void stockIsSetTo(String plant, int quantity) {
        Database.update("UPDATE plants SET quantity = ? WHERE id = ?", quantity, idOf(data.plantIds, plant));
    }

    /** The app cannot create a sale in the past. Example: sale 1 was made at "2026-11-15 06:00:00" UTC */
    @Given("sale {int} was made at {string} UTC")
    public void saleWasMadeAt(int saleId, String dateTime) {
        Database.update("UPDATE sales SET sold_at = ? WHERE id = ?", dateTime, saleId);
    }

    /** Works for categories, plants, sales and users. Example: the number of categories is 2 */
    @Then("the number of {word} is {int}")
    public void theNumberOfIs(String list, int count) {
        int total = Api.send("GET", "/api/admin/" + list, data.adminToken(), null)
                .then().statusCode(200).extract().path("data.totalElements");
        assertThat(total).as("number of " + list).isEqualTo(count);
    }

    private int create(String path, Object body) {
        return Api.send("POST", path, data.adminToken(), body).then().statusCode(201).extract().path("data.id");
    }

    private static int idOf(Map<String, Integer> ids, String name) {
        assertThat(ids).as("create \"" + name + "\" in an earlier Given step").containsKey(name);
        return ids.get(name);
    }
}
