package lk.group59.qa.pages.m5_catalog;

import static lk.group59.qa.support.Browser.testId;

import java.util.List;
import lk.group59.qa.support.Browser;

/** Shared Client App header bar (Guest vs logged-in Client links). */
public class ClientHeader {

    private final Browser browser;

    public ClientHeader(Browser browser) {
        this.browser = browser;
    }

    public boolean showsLoginLink() {
        return !browser.texts("[data-testid='header-login']").isEmpty();
    }

    public boolean showsRegisterLink() {
        return !browser.texts("[data-testid='header-register']").isEmpty();
    }

    public boolean showsMyPurchasesLink() {
        return !browser.texts("[data-testid='header-my-purchases']").isEmpty();
    }

    public boolean showsLogoutLink() {
        return !browser.texts("[data-testid='header-logout']").isEmpty();
    }

    public List<String> guestLinkTexts() {
        return List.of(browser.text(testId("header-login")), browser.text(testId("header-register")));
    }
}
