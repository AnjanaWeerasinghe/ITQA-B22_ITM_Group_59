package lk.group59.qa.steps.m2_plant;

import static lk.group59.qa.support.Browser.testId;
import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.util.List;
import java.util.Map;
import lk.group59.qa.pages.m2_plant.PlantFormPage;
import lk.group59.qa.pages.m2_plant.PlantListPage;
import lk.group59.qa.support.Browser;

/** Step definitions for M2 Plant Management UI tests. Every sentence is unique across the project. */
public class PlantSteps {

    private final Browser browser;
    private final PlantListPage list;
    private final PlantFormPage form;

    public PlantSteps(Browser browser, PlantListPage list, PlantFormPage form) {
        this.browser = browser;
        this.list = list;
        this.form = form;
    }

    // ---- Plant List page -----------------------------------------------------------------

    @Given("I am on the Plant List page")
    @When("I open the Plant List page")
    public void iAmOnThePlantListPage() {
        list.open();
    }

    @When("I search the plant list for {string}")
    public void iSearchThePlantListFor(String text) {
        list.search(text);
    }

    @When("I filter the plant list by category {string}")
    public void iFilterThePlantListByCategory(String category) {
        list.filterByCategory(category);
    }

    @When("I click Delete on the plant {string}")
    public void iClickDeleteOnThePlant(String plantName) {
        list.clickDelete(plantName);
    }

    @Then("the plant list shows {int} plants")
    public void thePlantListShowsCount(int expected) {
        assertThat(list.rowCount()).as("number of plant rows").isEqualTo(expected);
    }

    @Then("the plant list shows these plants in order:")
    public void thePlantListShowsThesePlantsInOrder(DataTable table) {
        List<String> expected = table.asList();
        assertThat(list.plantNames(expected)).containsExactlyElementsOf(expected);
    }

    @Then("every plant row shows name, category, two-decimal price, quantity, Edit and Delete")
    public void everyPlantRowShowsColumnsAndActions() {
        int rows = list.rowCount();
        assertThat(rows).as("plant row count").isPositive();
        assertThat(list.columnTexts("name")).as("plant names").hasSize(rows).allMatch(s -> !s.isBlank());
        assertThat(list.columnTexts("category")).as("plant categories").hasSize(rows).allMatch(s -> !s.isBlank());
        assertThat(list.columnTexts("price")).as("plant prices").hasSize(rows)
                .allMatch(s -> s.matches("\\d+\\.\\d{2}"));
        assertThat(list.columnTexts("quantity")).as("plant quantities").hasSize(rows)
                .allMatch(s -> s.matches("^\\d+.*"));
        assertThat(list.editButtonCount()).as("Edit buttons").isEqualTo(rows);
        assertThat(list.deleteButtonCount()).as("Delete buttons").isEqualTo(rows);
    }

    @Then("the plant list has an {string} button")
    public void thePlantListHasAnButton(String expected) {
        assertThat(list.addButtonText()).isEqualTo(expected);
    }

    @Then("the plant {string} shows price {string}")
    public void thePlantShowsPrice(String plantName, String expectedPrice) {
        assertThat(list.priceOf(plantName)).isEqualTo(expectedPrice);
    }

    @Then("the plant {string} shows price {string} and quantity {string}")
    public void thePlantShowsPriceAndQuantity(String plantName, String expectedPrice, String expectedQuantity) {
        assertThat(list.priceOf(plantName)).isEqualTo(expectedPrice);
        assertThat(list.quantityTextOf(plantName)).contains(expectedQuantity);
    }

    @Then("the plant {string} shows a Low badge")
    public void thePlantShowsALowBadge(String plantName) {
        assertThat(list.hasLowBadge(plantName)).as(plantName + " Low badge").isTrue();
    }

    @Then("the plant {string} does not show a Low badge")
    public void thePlantDoesNotShowALowBadge(String plantName) {
        assertThat(list.hasLowBadge(plantName)).as(plantName + " Low badge").isFalse();
    }

    @Then("the plant list is empty and shows {string}")
    public void thePlantListIsEmptyAndShows(String expected) {
        assertThat(list.rowCount()).as("plant rows").isZero();
        assertThat(list.emptyMessage()).isEqualTo(expected);
    }

    @Then("the plant delete confirmation dialog asks about {string}")
    public void thePlantDeleteConfirmationDialogAsksAbout(String plantName) {
        String message = browser.text(testId("confirm-message"));
        assertThat(message).containsIgnoringCase("delete").contains(plantName);
    }

    // ---- Add / Edit Plant pages ----------------------------------------------------------

    @Given("I am on the Add Plant page")
    @When("I open the Add Plant page")
    public void iAmOnTheAddPlantPage() {
        form.openAdd();
    }

    @Then("the Add Plant Category dropdown offers only:")
    public void theAddPlantCategoryDropdownOffersOnly(DataTable table) {
        List<String> expected = table.asList();
        assertThat(form.categoryOptions()).containsExactlyInAnyOrderElementsOf(expected);
    }

    @When("I add a plant with:")
    public void iAddAPlantWith(DataTable table) {
        Map<String, String> values = table.asMap();
        form.openAdd();
        if (values.containsKey("name")) {
            form.enterName(values.get("name"));
        }
        if (values.containsKey("category")) {
            form.chooseCategory(values.get("category"));
        }
        if (values.containsKey("price")) {
            form.enterPrice(values.get("price"));
        }
        if (values.containsKey("quantity")) {
            form.enterQuantity(values.get("quantity"));
        }
        form.save();
    }

    @When("I submit the Add Plant form with all fields empty")
    public void iSubmitTheAddPlantFormEmpty() {
        form.openAdd();
        form.save();
    }

    @When("I edit plant {int} to change its price to {string}")
    public void iEditPlantToChangePrice(int plantId, String newPrice) {
        form.openEdit(plantId);
        form.enterPrice(newPrice);
        form.save();
    }

    @Then("the plant {word} error is {string} in red")
    public void thePlantFieldErrorIsInRed(String field, String expected) {
        assertThat(form.fieldError(field)).isEqualTo(expected);
        assertThat(form.fieldErrorIsRed(field)).as(field + " error colour is red").isTrue();
    }

    @Then("the Add Plant form shows these errors in red:")
    public void theAddPlantFormShowsTheseErrorsInRed(DataTable table) {
        table.asMap().forEach((field, expected) -> {
            assertThat(form.fieldError(field)).as(field + " error").isEqualTo(expected);
            assertThat(form.fieldErrorIsRed(field)).as(field + " error colour is red").isTrue();
        });
    }
}
