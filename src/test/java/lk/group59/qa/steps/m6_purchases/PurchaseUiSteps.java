package lk.group59.qa.steps.m6_purchases;

import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import lk.group59.qa.pages.m6_purchases.BuyPlantPage;
import lk.group59.qa.pages.m6_purchases.MyPurchasesPage;
import lk.group59.qa.support.Api;
import lk.group59.qa.support.TestData;

/** Steps used only by the M6 Buy Plant and My Purchases UI tests. */
public class PurchaseUiSteps {

    private final BuyPlantPage buyPlant;
    private final MyPurchasesPage myPurchases;
    private final TestData data;

    public PurchaseUiSteps(BuyPlantPage buyPlant, MyPurchasesPage myPurchases, TestData data) {
        this.buyPlant = buyPlant;
        this.myPurchases = myPurchases;
        this.data = data;
    }

    // ---- Buy Plant page ------------------------------------------------------------------

    @Given("I am on the Buy Plant page of plant {int}")
    public void iAmOnTheBuyPlantPage(int plantId) {
        buyPlant.open(plantId);
    }

    @When("I enter {string} as the Buy Plant quantity")
    public void iEnterTheBuyPlantQuantity(String quantity) {
        buyPlant.enterQuantity(quantity);
    }

    @When("I click Confirm Purchase")
    public void iClickConfirmPurchase() {
        buyPlant.confirmPurchase();
    }

    @When("I click Cancel on the Buy Plant page")
    public void iClickCancelOnTheBuyPlantPage() {
        buyPlant.cancel();
    }

    /** Rows: plant, unitPrice, availableStock, quantity. */
    @Then("the Buy Plant page shows:")
    public void theBuyPlantPageShows(DataTable table) {
        table.asMap().forEach((field, expected) -> {
            String actual = switch (field) {
                case "plant" -> buyPlant.plantName();
                case "unitPrice" -> buyPlant.unitPrice();
                case "availableStock" -> buyPlant.availableStock();
                case "quantity" -> buyPlant.quantity();
                default -> throw new IllegalArgumentException("Unknown Buy Plant field: " + field);
            };
            assertThat(actual).as(field + " on the Buy Plant page").isEqualTo(expected);
        });
    }

    @Then("the Buy Plant total price is {string}")
    public void theBuyPlantTotalPriceIs(String expected) {
        assertThat(buyPlant.totalPriceWhenReady(expected)).as("Total Price").containsExactly(expected);
    }

    @Then("the Buy Plant quantity error is {string} in red")
    public void theBuyPlantQuantityErrorIsInRed(String expected) {
        assertThat(buyPlant.quantityError()).isEqualTo(expected);
        assertThat(buyPlant.quantityErrorIsRed()).as("quantity error is shown in red").isTrue();
    }

    @Then("the Buy Plant page shows the out-of-stock message {string}")
    public void theBuyPlantPageShowsTheOutOfStockMessage(String expected) {
        assertThat(buyPlant.outOfStockMessage()).isEqualTo(expected);
    }

    @Then("the Confirm Purchase button is disabled")
    public void theConfirmPurchaseButtonIsDisabled() {
        assertThat(buyPlant.confirmPurchaseIsEnabled()).as("Confirm Purchase button enabled").isFalse();
    }

    @Then("the Buy Plant page shows {string} instead of the purchase form")
    public void theBuyPlantPageShowsNotFound(String expected) {
        assertThat(buyPlant.notFoundMessage()).isEqualTo(expected);
    }

    /** Reads the stock through the Admin API, so the check does not depend on the page being tested. */
    @Then("after the purchase attempt the stock of {string} is {int}")
    public void afterThePurchaseAttemptTheStockIs(String plant, int expected) {
        int actual = Api.send("GET", "/api/admin/plants/" + data.plantIds.get(plant), data.adminToken(), null)
                .then().statusCode(200).extract().path("data.quantity");
        assertThat(actual).as("stock of " + plant).isEqualTo(expected);
    }

    // ---- My Purchases page ---------------------------------------------------------------

    @When("I open the My Purchases page")
    public void iOpenTheMyPurchasesPage() {
        myPurchases.open();
    }

    @When("I click the Total Price header of My Purchases")
    public void iClickTheTotalPriceHeader() {
        myPurchases.clickTotalPriceHeader();
    }

    @Then("My Purchases has the columns:")
    public void myPurchasesHasTheColumns(List<String> expected) {
        assertThat(myPurchases.columnHeaders()).isEqualTo(expected);
    }

    /** Columns: plant, quantity, unit price, total. Checks the order and that there are no other rows. */
    @Then("My Purchases shows exactly:")
    public void myPurchasesShowsExactly(DataTable table) {
        List<String> expected = new ArrayList<>();
        for (Map<String, String> row : table.asMaps()) {
            expected.add(row.get("plant"));
            expected.add(row.get("quantity"));
            expected.add(row.get("unit price"));
            expected.add(row.get("total"));
        }
        assertThat(myPurchases.rowsWhenReady(expected))
                .as("plant, quantity, unit price and total of each purchase").isEqualTo(expected);
    }

    /** Checks the format only. The wrong time zone (BUG-008) is not part of any Task 1 test case. */
    @Then("every My Purchases row shows a purchase date")
    public void everyMyPurchasesRowShowsAPurchaseDate() {
        List<String> dates = myPurchases.purchaseDates();
        assertThat(dates).hasSize(myPurchases.rowCount()).isNotEmpty();
        // Some Chrome versions shorten September to "Sept".
        assertThat(dates).allMatch(date -> date.matches("\\d{2} [A-Z][a-z]{2,3} \\d{4}, \\d{2}:\\d{2}"),
                "looks like 26 Nov 2026, 14:05");
    }

    @Then("the My Purchases totals from top to bottom are:")
    public void theMyPurchasesTotalsAre(List<String> expected) {
        assertThat(myPurchases.totalsWhenReady(expected)).isEqualTo(expected);
    }

    @Then("My Purchases is empty and shows {string}")
    public void myPurchasesIsEmptyAndShows(String expected) {
        assertThat(myPurchases.emptyMessage()).isEqualTo(expected);
        assertThat(myPurchases.rowCount()).as("purchase rows").isZero();
    }
}
