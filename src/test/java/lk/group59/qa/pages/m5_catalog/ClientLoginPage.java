package lk.group59.qa.pages.m5_catalog;

import static lk.group59.qa.support.Browser.testId;

import lk.group59.qa.support.Browser;

/** Client App Login page (/client/login). */
public class ClientLoginPage {

    private final Browser browser;

    public ClientLoginPage(Browser browser) {
        this.browser = browser;
    }

    public void logIn(String username, String password) {
        browser.type(testId("login-username"), username);
        browser.type(testId("login-password"), password);
        browser.click(testId("login-submit"));
    }
}
