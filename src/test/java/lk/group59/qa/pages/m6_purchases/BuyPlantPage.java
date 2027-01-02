package lk.group59.qa.pages.m6_purchases;

import static lk.group59.qa.support.Browser.testId;

import java.util.List;
import lk.group59.qa.support.Browser;

/** Client App Buy Plant page: /client/plants/{id}/buy (SRS 7.5). */
public class BuyPlantPage {

    private final Browser browser;

    public BuyPlantPage(Browser browser) {
        this.browser = browser;
    }

    /** Opens the page for a plant that exists and waits until its details are shown. */
    public void open(int plantId) {
        browser.open("/client/plants/" + plantId + "/buy");
        browser.find(testId("buy-card"));
    }

    public String plantName() {
        return browser.text(testId("buy-plant-name"));
    }

    public String unitPrice() {
        return browser.text(testId("buy-unit-price"));
    }

    public String availableStock() {
        return browser.text(testId("buy-available-stock"));
    }

    public String quantity() {
        return browser.find(testId("buy-quantity")).getDomProperty("value");
    }

    /** An empty text clears the field. */
    public void enterQuantity(String quantity) {
        browser.type(testId("buy-quantity"), quantity);
    }

    public List<String> totalPriceWhenReady(String expected) {
        return browser.textsWhenReady("[data-testid='buy-total-price']", List.of(expected));
    }

    public void confirmPurchase() {
        browser.click(testId("confirm-purchase"));
    }

    public boolean confirmPurchaseIsEnabled() {
        return browser.find(testId("confirm-purchase")).isEnabled();
    }

    public void cancel() {
        browser.click(testId("cancel-purchase"));
    }

    public String quantityError() {
        return browser.text(testId("buy-quantity-error"));
    }

    public boolean quantityErrorIsRed() {
        return browser.isShownInRed(testId("buy-quantity-error"));
    }

    public String outOfStockMessage() {
        return browser.text(testId("out-of-stock-message"));
    }

    public String notFoundMessage() {
        return browser.text(testId("not-found-message"));
    }
}
