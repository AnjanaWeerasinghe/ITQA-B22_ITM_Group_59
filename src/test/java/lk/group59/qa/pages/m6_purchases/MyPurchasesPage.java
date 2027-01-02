package lk.group59.qa.pages.m6_purchases;

import static lk.group59.qa.support.Browser.testId;

import java.util.List;
import lk.group59.qa.support.Browser;
import org.openqa.selenium.By;

/** Client App My Purchases page: /client/purchases (SRS 7.6). */
public class MyPurchasesPage {

    private static final String TABLE = "[data-testid='purchases-table']";
    private static final String ROW = TABLE + " tbody tr[data-id]";
    private static final String ROW_CELLS = ROW + " .purchase-plant, " + ROW + " .purchase-quantity, "
            + ROW + " .purchase-unit-price, " + ROW + " .purchase-total";

    private final Browser browser;

    public MyPurchasesPage(Browser browser) {
        this.browser = browser;
    }

    public void open() {
        browser.open("/client/purchases");
        browser.waitUntilLoaded();
    }

    public List<String> columnHeaders() {
        return browser.texts(TABLE + " thead th");
    }

    /** Plant, quantity, unit price and total price of each row, from top to bottom. */
    public List<String> rowsWhenReady(List<String> expectedCells) {
        return browser.textsWhenReady(ROW_CELLS, expectedCells);
    }

    public List<String> totalsWhenReady(List<String> expected) {
        return browser.textsWhenReady(ROW + " .purchase-total", expected);
    }

    public List<String> purchaseDates() {
        return browser.texts(ROW + " .purchase-date");
    }

    public int rowCount() {
        return browser.texts(ROW).size();
    }

    public String emptyMessage() {
        return browser.text(testId("purchases-empty"));
    }

    public void clickTotalPriceHeader() {
        browser.click(By.cssSelector(TABLE + " th[data-sort='totalPrice'] button"));
    }
}
