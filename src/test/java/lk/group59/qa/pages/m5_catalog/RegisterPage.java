package lk.group59.qa.pages.m5_catalog;

import static lk.group59.qa.support.Browser.testId;

import lk.group59.qa.support.Browser;

/** Client App Registration page (/client/register). */
public class RegisterPage {

    private final Browser browser;

    public RegisterPage(Browser browser) {
        this.browser = browser;
    }

    public void open() {
        browser.open("/client/register");
    }

    public void enterFullName(String value) {
        browser.type(testId("register-full-name"), value);
    }

    public void enterEmail(String value) {
        browser.type(testId("register-email"), value);
    }

    public void enterUsername(String value) {
        browser.type(testId("register-username"), value);
    }

    public void enterPassword(String value) {
        browser.type(testId("register-password"), value);
    }

    public void enterConfirmPassword(String value) {
        browser.type(testId("register-confirm-password"), value);
    }

    public void submit() {
        browser.click(testId("register-submit"));
    }

    public String fieldError(String fieldTestIdPrefix) {
        return browser.text(testId(fieldTestIdPrefix + "-error"));
    }

    public boolean fieldErrorIsRed(String fieldTestIdPrefix) {
        return browser.isShownInRed(testId(fieldTestIdPrefix + "-error"));
    }
}
