package lk.group59.qa.steps.m3_sales;

import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import lk.group59.qa.pages.m3_sales.DashboardPage;
import lk.group59.qa.pages.m3_sales.SalesListPage;
import lk.group59.qa.pages.m3_sales.SellPlantPage;
import lk.group59.qa.support.Api;
import lk.group59.qa.support.TestData;

/** Steps used only by the M3 Sales Management and Dashboard UI tests. */
public class SalesUiSteps {

    private final DashboardPage dashboard;
    private final SalesListPage salesList;
    private final SellPlantPage sellPlant;
    private final TestData data;

    public SalesUiSteps(
            DashboardPage dashboard,
            SalesListPage salesList,
            SellPlantPage sellPlant,
            TestData data) {
        this.dashboard = dashboard;
        this.salesList = salesList;
        this.sellPlant = sellPlant;
        this.data = data;
    }

    // ---- Dashboard page ------------------------------------------------------------------

    @When("I open the Admin Dashboard page")
    public void iOpenTheAdminDashboardPage() {
        dashboard.open();
    }

    @Then("the Admin Dashboard summary shows:")
    public void theAdminDashboardSummaryShows(DataTable table) {
        Map<String, String> expected = table.asMap();
        assertThat(dashboard.mainCategories()).as("Main categories").isEqualTo(expected.get("mainCategories"));
        assertThat(dashboard.subCategories()).as("Sub-categories").isEqualTo(expected.get("subCategories"));
        assertThat(dashboard.totalPlants()).as("Total plants").isEqualTo(expected.get("totalPlants"));
        assertThat(dashboard.lowStock()).as("Low stock").isEqualTo(expected.get("lowStock"));
        assertThat(dashboard.totalSales()).as("Total sales").isEqualTo(expected.get("totalSales"));
        assertThat(dashboard.totalRevenue()).as("Total revenue").isEqualTo(expected.get("totalRevenue"));
        assertThat(dashboard.totalUsers()).as("Total users").isEqualTo(expected.get("totalUsers"));
        assertThat(dashboard.activeUsers()).as("Active users").isEqualTo(expected.get("activeUsers"));
        assertThat(dashboard.inactiveUsers()).as("Inactive users").isEqualTo(expected.get("inactiveUsers"));
    }

    @Then("every Admin Dashboard total matches its list page total")
    public void everyAdminDashboardTotalMatchesItsListPageTotal() {
        dashboard.open();
        int dashboardCategories = parseCount(dashboard.mainCategories()) + parseCount(dashboard.subCategories());
        int dashboardPlants = parseCount(dashboard.totalPlants());
        int dashboardSales = parseCount(dashboard.totalSales());
        int dashboardUsers = parseCount(dashboard.totalUsers());

        assertThat(dashboard.readTotalFromListPage("/admin/categories"))
                .as("Categories list total matches Dashboard")
                .isEqualTo(dashboardCategories);
        assertThat(dashboard.readTotalFromListPage("/admin/plants"))
                .as("Plants list total matches Dashboard")
                .isEqualTo(dashboardPlants);
        assertThat(dashboard.readTotalFromListPage("/admin/sales"))
                .as("Sales list total matches Dashboard")
                .isEqualTo(dashboardSales);
        assertThat(dashboard.readTotalFromListPage("/admin/users"))
                .as("Users list total matches Dashboard")
                .isEqualTo(dashboardUsers);
    }

    // ---- Sales List page -----------------------------------------------------------------

    @Given("I am on the Admin Sales List page")
    public void iAmOnTheAdminSalesListPage() {
        salesList.open();
    }

    @When("I search the sales list for {string}")
    public void iSearchTheSalesListFor(String text) {
        salesList.search(text);
    }

    @Then("the sales customer type filter is set to {string}")
    public void theSalesCustomerTypeFilterIsSetTo(String expected) {
        assertThat(salesList.selectedCustomerType()).isEqualTo(expected);
    }

    @When("I filter the sales list by customer type {string}")
    public void iFilterTheSalesListByCustomerType(String customerType) {
        salesList.filterByCustomerType(customerType);
    }

    @When("I filter the sales list from {string} to {string}")
    public void iFilterTheSalesListFromTo(String soldFrom, String soldTo) {
        salesList.filterBySoldDates(soldFrom, soldTo);
    }

    @Then("the sales list sold-to date error is {string} in red")
    public void theSalesListSoldToDateErrorIsInRed(String expected) {
        assertThat(salesList.soldToError()).isEqualTo(expected);
        assertThat(salesList.soldToErrorIsRed()).as("soldTo error is shown in red").isTrue();
    }

    @Then("the sales list is sorted by {string} {word}")
    public void theSalesListIsSortedBy(String column, String direction) {
        assertThat(salesList.sortDirection(column)).isEqualTo(direction);
    }

    @Then("the sales list shows exactly:")
    public void theSalesListShowsExactly(DataTable table) {
        List<String> expected = new ArrayList<>();
        for (Map<String, String> row : table.asMaps()) {
            expected.add(row.get("plant"));
            expected.add(row.get("quantity"));
            expected.add(row.get("total"));
            expected.add(row.get("customer"));
        }
        assertThat(salesList.rows(expected)).as("plant, quantity, total and customer of each row").isEqualTo(expected);
    }

    @Then("every row in the sales list shows a formatted sold date")
    public void everyRowInTheSalesListShowsAFormattedSoldDate() {
        List<String> dates = salesList.soldDates();
        assertThat(dates).isNotEmpty();
        dates.forEach(date -> assertThat(date)
                .as("sold date in Sri Lanka format (dd MMM yyyy, HH:mm)")
                .matches("\\d{2} [A-Z][a-z]{2} \\d{4}, \\d{2}:\\d{2}"));
    }

    @Then("the sales list is empty and shows {string}")
    public void theSalesListIsEmptyAndShows(String expectedMessage) {
        assertThat(salesList.emptyMessage()).isEqualTo(expectedMessage);
        assertThat(salesList.rowCount()).as("sales rows").isZero();
    }

    @When("I click Delete on the sale of {string} to {string}")
    public void iClickDeleteOnTheSale(String plantName, String customer) {
        salesList.clickDelete(plantName, customer);
    }

    // ---- Sell Plant page -----------------------------------------------------------------

    @When("I open the Sell Plant page")
    public void iOpenTheSellPlantPage() {
        sellPlant.open();
    }

    @Then("the Sell Plant dropdown lists only these in-stock plants in order:")
    public void theSellPlantDropdownListsOnlyInOrder(List<String> expectedOptions) {
        assertThat(sellPlant.inStockPlantOptions()).containsExactlyElementsOf(expectedOptions);
    }

    @When("on the Sell Plant page I sell {string} with quantity {string}")
    public void onTheSellPlantPageISellWithQuantity(String plantName, String quantity) {
        sellPlant.open();
        sellPlant.choosePlantByName(plantName);
        sellPlant.enterQuantity(quantity);
        sellPlant.submit();
    }

    @When("on the Sell Plant page I submit quantity {string} without selecting a plant")
    public void onTheSellPlantPageISubmitWithoutPlant(String quantity) {
        sellPlant.open();
        sellPlant.enterQuantity(quantity);
        sellPlant.submit();
    }

    @Then("the Sell Plant plant error is {string} in red")
    public void theSellPlantPlantErrorIsInRed(String expected) {
        assertThat(sellPlant.plantError()).isEqualTo(expected);
        assertThat(sellPlant.plantErrorIsRed()).as("plant error is shown in red").isTrue();
    }

    @Then("the Sell Plant quantity error is {string} in red")
    public void theSellPlantQuantityErrorIsInRed(String expected) {
        assertThat(sellPlant.quantityError()).isEqualTo(expected);
        assertThat(sellPlant.quantityErrorIsRed()).as("quantity error is shown in red").isTrue();
    }

    @Then("after the sales action the stock of plant {int} is {int}")
    public void afterTheSalesActionTheStockOfPlantIs(int plantId, int expectedStock) {
        int actualStock = Api.send("GET", "/api/admin/plants/" + plantId, data.adminToken(), null)
                .then()
                .statusCode(200)
                .extract()
                .path("data.quantity");
        assertThat(actualStock).as("stock of plant " + plantId).isEqualTo(expectedStock);
    }

    @When("for the sales price check I change plant {int} price to {string} on the Edit Plant page")
    public void forTheSalesPriceCheckIChangePlantPrice(int plantId, String newPrice) {
        sellPlant.updatePlantPriceOnEditPage(plantId, newPrice);
    }

    private static int parseCount(String formatted) {
        return Integer.parseInt(formatted.replace(",", ""));
    }
}
