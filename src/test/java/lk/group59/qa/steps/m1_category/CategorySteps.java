package lk.group59.qa.steps.m1_category;

import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.datatable.DataTable;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.IntStream;
import lk.group59.qa.pages.m1_category.CategoryFormPage;
import lk.group59.qa.pages.m1_category.CategoryListPage;

/** Steps used only by the M1 Category Management UI tests. */
public class CategorySteps {

    private final CategoryListPage list;
    private final CategoryFormPage form;

    public CategorySteps(CategoryListPage list, CategoryFormPage form) {
        this.list = list;
        this.form = form;
    }

    // ---- Category List page --------------------------------------------------------------

    @Given("I am on the Category List page")
    public void iAmOnTheCategoryListPage() {
        list.open();
    }

    @When("I search the categories for {string}")
    public void iSearchTheCategoriesFor(String text) {
        list.search(text);
    }

    @When("I filter the categories by parent {string}")
    public void iFilterTheCategoriesByParent(String parent) {
        list.filterByParent(parent);
    }

    @When("I click the {string} header of the category list")
    public void iClickTheHeader(String column) {
        list.clickSortHeader(column.toLowerCase());
    }

    @When("I click Delete on the category {string}")
    public void iClickDelete(String category) {
        list.clickDelete(category);
    }

    /** Checks every row and the order. Leave parent empty for a main category. */
    @Then("the category list shows exactly:")
    public void theCategoryListShowsExactly(DataTable table) {
        List<String> expected = new ArrayList<>();
        for (Map<String, String> row : table.asMaps()) {
            expected.add(row.get("name"));
            expected.add(row.get("parent") == null ? CategoryListPage.NO_PARENT : row.get("parent"));
        }
        assertThat(list.namesAndParents(expected)).as("name and parent of each row").isEqualTo(expected);
    }

    @Then("the category list shows IDs {int} to {int} in order")
    public void theCategoryListShowsIds(int first, int last) {
        List<String> expected = IntStream.rangeClosed(first, last).mapToObj(String::valueOf).toList();
        assertThat(list.ids(expected)).isEqualTo(expected);
    }

    @Then("every category row has an Edit and a Delete button")
    public void everyRowHasEditAndDelete() {
        assertThat(list.rowCount()).as("rows").isPositive();
        assertThat(list.editButtonCount()).as("Edit buttons").isEqualTo(list.rowCount());
        assertThat(list.deleteButtonCount()).as("Delete buttons").isEqualTo(list.rowCount());
    }

    @Then("the category list has an {string} button")
    public void theCategoryListHasButton(String expected) {
        assertThat(list.addButtonText()).isEqualTo(expected);
    }

    @Then("the category list is sorted by {string} {word}")
    public void theCategoryListIsSortedBy(String column, String direction) {
        assertThat(list.sortDirection(column.toLowerCase())).isEqualTo(direction);
    }

    @Then("the category list is empty and shows {string}")
    public void theCategoryListIsEmpty(String message) {
        assertThat(list.emptyMessage()).isEqualTo(message);
        assertThat(list.rowCount()).as("rows").isZero();
    }

    // ---- Add and Edit Category pages -----------------------------------------------------

    @When("I add a category named {string}")
    public void iAddACategory(String name) {
        form.openAdd();
        form.enterName(name);
        form.save();
    }

    @When("I add a category named {string} under {string}")
    public void iAddACategoryUnder(String name, String parent) {
        form.openAdd();
        form.enterName(name);
        form.chooseParent(parent);
        form.save();
    }

    @When("I type the category name {string} and click Cancel")
    public void iTypeTheNameAndCancel(String name) {
        form.openAdd();
        form.enterName(name);
        form.cancel();
    }

    @When("I open the Edit page of category {int}")
    public void iOpenTheEditPage(int id) {
        form.openEdit(id);
    }

    @Then("the category name error is {string} in red")
    public void theCategoryNameErrorIs(String expected) {
        assertThat(form.nameError()).isEqualTo(expected);
        assertThat(form.nameErrorIsRed()).as("error is shown in red").isTrue();
    }

    @Then("the Parent Category dropdown offers only:")
    public void theParentDropdownOffersOnly(List<String> expected) {
        assertThat(form.parentOptions()).containsExactlyInAnyOrderElementsOf(expected);
    }

    @Then("the Edit page shows {string} instead of the category form")
    public void theEditPageShows(String expected) {
        assertThat(form.notFoundMessage()).isEqualTo(expected);
    }
}
