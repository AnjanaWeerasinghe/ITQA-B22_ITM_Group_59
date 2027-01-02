package lk.group59.qa.steps.m5_catalog;

import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.datatable.DataTable;
import io.cucumber.java.After;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.concurrent.locks.LockSupport;
import lk.group59.qa.pages.m5_catalog.ClientHeader;
import lk.group59.qa.pages.m5_catalog.ClientLoginPage;
import lk.group59.qa.pages.m5_catalog.PlantCatalogPage;
import lk.group59.qa.pages.m5_catalog.PlantDetailsPage;
import lk.group59.qa.pages.m5_catalog.RegisterPage;

/** Steps used only by the M5 Registration, Navigation, Plant Catalog and Plant Details UI tests. */
public class CatalogUiSteps {

    private final RegisterPage registerPage;
    private final ClientHeader header;
    private final ClientLoginPage loginPage;
    private final PlantCatalogPage catalogPage;
    private final PlantDetailsPage detailsPage;

    // Optional pause for live demos: pass -Ddemo.pauseMs=1500 when running Maven.
    // Defaults to 0 so normal runs and Jenkins stay fast.
    private static final long DEMO_PAUSE_MS = Long.getLong("demo.pauseMs", 0L);

    public CatalogUiSteps(
            RegisterPage registerPage,
            ClientHeader header,
            ClientLoginPage loginPage,
            PlantCatalogPage catalogPage,
            PlantDetailsPage detailsPage) {
        this.registerPage = registerPage;
        this.header = header;
        this.loginPage = loginPage;
        this.catalogPage = catalogPage;
        this.detailsPage = detailsPage;
    }

    @After(value = "@M5 and @UI", order = 20000)
    public void pauseBeforeClosingBrowserForDemo() {
        demoPause();
    }

    // ---- Registration page ---------------------------------------------------------------

    @Given("I am on the Client Registration page")
    public void iAmOnRegistrationPage() {
        registerPage.open();
        demoPause();
    }

    @When("I register with the following details:")
    public void iRegisterWithDetails(DataTable table) {
        Map<String, String> values = table.asMap();
        registerPage.open();
        registerPage.enterFullName(nonNull(values.get("fullName")));
        registerPage.enterEmail(nonNull(values.get("email")));
        registerPage.enterUsername(nonNull(values.get("username")));
        registerPage.enterPassword(nonNull(values.get("password")));
        registerPage.enterConfirmPassword(nonNull(values.get("confirmPassword")));
        demoPause();
        registerPage.submit();
        demoPause();
    }

    @When("I submit an empty registration form")
    public void iSubmitEmptyRegistrationForm() {
        registerPage.open();
        demoPause();
        registerPage.submit();
        demoPause();
    }

    @Then("the registration {word} error is {string} in red")
    public void theRegistrationFieldErrorIsInRed(String field, String expectedMessage) {
        String testIdPrefix = switch (field) {
            case "fullName" -> "register-full-name";
            case "email" -> "register-email";
            case "username" -> "register-username";
            case "password" -> "register-password";
            case "confirmPassword" -> "register-confirm-password";
            default -> throw new IllegalArgumentException("Unknown registration field: " + field);
        };
        assertThat(registerPage.fieldError(testIdPrefix)).as(field + " error text").isEqualTo(expectedMessage);
        assertThat(registerPage.fieldErrorIsRed(testIdPrefix)).as(field + " error is red").isTrue();
    }

    @Then("the registration form shows these errors in red:")
    public void theRegistrationFormShowsErrorsInRed(DataTable table) {
        table.asMap().forEach(this::theRegistrationFieldErrorIsInRed);
    }

    // ---- Header & navigation -------------------------------------------------------------

    @Then("the Client header shows Guest links only")
    public void theClientHeaderShowsGuestLinksOnly() {
        assertThat(header.showsLoginLink()).as("Login link shown").isTrue();
        assertThat(header.showsRegisterLink()).as("Register link shown").isTrue();
        assertThat(header.guestLinkTexts()).containsExactly("Login", "Register");
        assertThat(header.showsMyPurchasesLink()).as("My Purchases link hidden").isFalse();
        assertThat(header.showsLogoutLink()).as("Logout link hidden").isFalse();
    }

    @When("I log in on the Client Login page as {string} with password {string}")
    public void iLogInOnClientLoginPage(String username, String password) {
        loginPage.logIn(username, password);
        demoPause();
    }

    // ---- Plant Catalog page --------------------------------------------------------------

    @Given("I am on the Plant Catalog page")
    public void iAmOnPlantCatalogPage() {
        catalogPage.open();
        demoPause();
    }

    @Then("the catalog shows {int} plants sorted by name ascending")
    public void theCatalogShowsPlantsSortedByName(int expectedCount) {
        List<String> names = catalogPage.plantNames();
        assertThat(names).as("catalog plant count").hasSize(expectedCount);
        assertThat(names).isSortedAccordingTo(Comparator.comparing(String::toLowerCase));
    }

    @Then("every catalog plant card shows name, category, price, stock badge and Buy button")
    public void everyCatalogCardShowsDetails() {
        assertThat(catalogPage.everyCardHasDetails()).isTrue();
    }

    @Then("the catalog plant {string} shows price {string}")
    public void theCatalogPlantShowsPrice(String plantName, String expectedPrice) {
        assertThat(catalogPage.priceOf(plantName)).as("price of " + plantName).isEqualTo(expectedPrice);
    }

    @Then("the catalog plant {string} has a {string} badge {string} and Buy button enabled is {word}")
    public void theCatalogPlantHasBadgeAndBuyState(
            String plantName, String expectedColor, String expectedLabel, String enabledText) {
        boolean expectedEnabled = Boolean.parseBoolean(enabledText);
        assertThat(catalogPage.badgeTextOf(plantName)).as(plantName + " badge text").isEqualTo(expectedLabel);
        assertThat(catalogPage.badgeColorOf(plantName)).as(plantName + " badge color").isEqualTo(expectedColor);
        assertThat(catalogPage.buyButtonEnabled(plantName))
                .as(plantName + " Buy button enabled")
                .isEqualTo(expectedEnabled);
    }

    @Then("the catalog category filter offers:")
    public void theCatalogCategoryFilterOffers(List<String> expectedOptions) {
        assertThat(catalogPage.categoryFilterOptions()).containsAll(expectedOptions);
    }

    @When("I filter the catalog by category {string}")
    public void iFilterTheCatalogByCategory(String optionText) {
        catalogPage.filterByCategory(optionText);
        demoPause();
    }

    @Then("the catalog shows exactly these plants:")
    public void theCatalogShowsExactlyThesePlants(List<String> expectedNames) {
        assertThat(catalogPage.plantNamesWhenReady(expectedNames)).isEqualTo(expectedNames);
    }

    @When("I click Buy on {string} in the catalog")
    public void iClickBuyOnPlantInCatalog(String plantName) {
        catalogPage.clickBuy(plantName);
        demoPause();
    }

    // ---- Plant Details page --------------------------------------------------------------

    @When("I open the Plant Details page for plant {int}")
    public void iOpenPlantDetailsPage(int plantId) {
        detailsPage.open(plantId);
        demoPause();
    }

    @Then("the Plant Details page shows:")
    public void thePlantDetailsPageShows(DataTable table) {
        Map<String, String> expected = table.asMap();
        assertThat(detailsPage.name()).isEqualTo(expected.get("name"));
        assertThat(detailsPage.categoryPath()).isEqualTo(expected.get("category"));
        assertThat(detailsPage.price()).isEqualTo(expected.get("price"));
        assertThat(detailsPage.badgeText()).isEqualTo(expected.get("badgeText"));
        assertThat(detailsPage.badgeColor()).isEqualTo(expected.get("badgeColor"));
        assertThat(detailsPage.buyButtonEnabled()).isEqualTo(Boolean.parseBoolean(expected.get("buyEnabled")));
    }

    @When("I click Back to Catalog on the Plant Details page")
    public void iClickBackToCatalog() {
        detailsPage.clickBackToCatalog();
    }

    private static String nonNull(String value) {
        return value == null ? "" : value;
    }

    private static void demoPause() {
        if (DEMO_PAUSE_MS > 0) {
            LockSupport.parkNanos(DEMO_PAUSE_MS * 1_000_000L);
        }
    }
}
