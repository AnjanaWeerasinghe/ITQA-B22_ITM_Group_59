package lk.group59.qa.hooks;

import io.cucumber.java.After;
import io.cucumber.java.Before;
import io.cucumber.java.Scenario;
import lk.group59.qa.support.Browser;
import lk.group59.qa.support.Database;

/** Runs before and after every scenario. */
public class Hooks {

    private final Browser browser;

    public Hooks(Browser browser) {
        this.browser = browser;
    }

    @Before(order = 1)
    public void cleanDatabase() {
        Database.reset();
    }

    @Before(value = "@UI", order = 2)
    public void openChrome() {
        browser.start();
    }

    @After("@UI")
    public void closeChrome(Scenario scenario) {
        try {
            if (scenario.isFailed()) {
                scenario.attach(browser.screenshot(), "image/png", "Screenshot at failure");
            }
        } finally {
            browser.quit();
        }
    }
}
