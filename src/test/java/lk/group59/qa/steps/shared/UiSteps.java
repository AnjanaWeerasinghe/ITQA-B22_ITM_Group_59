package lk.group59.qa.steps.shared;

import static lk.group59.qa.support.Browser.testId;
import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import java.util.List;
import lk.group59.qa.support.Api;
import lk.group59.qa.support.Browser;
import org.openqa.selenium.By;

/** Shared steps for UI tests: login, messages, dialogs and paging. */
public class UiSteps {

    private final Browser browser;

    public UiSteps(Browser browser) {
        this.browser = browser;
    }

    @Given("admin is logged in to the Admin App")
    public void adminIsLoggedIn() {
        logIn("/admin/login", "admin", "/admin/dashboard");
    }

    @Given("{string} is logged in to the Client App")
    public void clientIsLoggedIn(String username) {
        logIn("/client/login", username, "/client/plants");
    }

    @When("I open {string}")
    public void iOpen(String path) {
        browser.open(path);
    }

    @When("I go to page {int}")
    public void iGoToPage(int number) {
        browser.click(By.cssSelector("[data-testid='pagination'] button[aria-label='Page " + number + "']"));
    }

    @When("I confirm the dialog")
    public void iConfirmTheDialog() {
        browser.click(testId("confirm-ok"));
    }

    @When("I cancel the dialog")
    public void iCancelTheDialog() {
        browser.click(testId("confirm-cancel"));
    }

    /** Use single quotes when the text has double quotes in it. */
    @Then("the dialog asks {string}")
    public void theDialogAsks(String expected) {
        assertThat(browser.text(testId("confirm-message"))).isEqualTo(expected);
    }

    @Then("the page shows the message {string}")
    public void thePageShowsTheMessage(String expected) {
        String alert = "[data-testid='page-alert'] .alert-text, [data-testid='login-alert'] .alert-text";
        assertThat(browser.textsWhenReady(alert, List.of(expected))).containsExactly(expected);
    }

    @Then("I am on the page {string}")
    public void iAmOnThePage(String expected) {
        assertThat(browser.pathWhenReady(expected)).isEqualTo(expected);
    }

    @Then("the list summary is {string}")
    public void theListSummaryIs(String expected) {
        assertThat(browser.textsWhenReady("[data-testid='list-summary']", List.of(expected))).containsExactly(expected);
    }

    private void logIn(String loginPage, String username, String firstPage) {
        browser.open(loginPage);
        browser.type(testId("login-username"), username);
        browser.type(testId("login-password"), Api.passwordOf(username));
        browser.click(testId("login-submit"));
        assertThat(browser.pathWhenReady(firstPage)).as("page after login").isEqualTo(firstPage);
    }
}
