package lk.group59.qa.pages.m3_sales;

import static lk.group59.qa.support.Browser.testId;

import java.util.List;
import lk.group59.qa.support.Browser;
import org.openqa.selenium.By;
import org.openqa.selenium.JavascriptExecutor;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.WrapsDriver;
import org.openqa.selenium.support.ui.Select;

/** Admin Sales List page: /admin/sales (SRS 6.5.1). */
public class SalesListPage {

    private static final String ROW = "[data-testid='sales-table'] tbody tr[data-id]";
    private static final String ROW_CELLS =
            ROW + " .sale-plant, " + ROW + " .sale-quantity, " + ROW + " .sale-total, " + ROW + " .sale-customer";

    private final Browser browser;

    public SalesListPage(Browser browser) {
        this.browser = browser;
    }

    public void open() {
        browser.open("/admin/sales");
        browser.waitUntilLoaded();
    }

    public void search(String text) {
        browser.type(testId("sale-search"), text);
        browser.click(testId("sale-search-button"));
        browser.waitUntilLoaded();
    }

    public String selectedCustomerType() {
        return new Select(browser.find(testId("sale-customer-type")))
                .getFirstSelectedOption()
                .getText()
                .trim();
    }

    /** Changing Customer type submits the filter form immediately (SRS 2.4 / 6.5.1). */
    public void filterByCustomerType(String customerType) {
        browser.choose(testId("sale-customer-type"), customerType);
        browser.waitUntilLoaded();
    }

    /** Sets ISO yyyy-MM-dd values on the HTML5 date inputs (independent of OS locale) and submits Search. */
    public void filterBySoldDates(String soldFrom, String soldTo) {
        setDateInput(testId("sale-sold-from"), soldFrom);
        setDateInput(testId("sale-sold-to"), soldTo);
        browser.click(testId("sale-search-button"));
        browser.waitUntilLoaded();
    }

    public String soldToError() {
        return browser.text(testId("sale-sold-to-error"));
    }

    public boolean soldToErrorIsRed() {
        return browser.isShownInRed(testId("sale-sold-to-error"));
    }

    public String sortDirection(String column) {
        return browser.find(By.cssSelector("[data-testid='sales-table'] th[data-sort='" + column + "']"))
                .getDomAttribute("aria-sort");
    }

    public void clickDelete(String plantName, String customer) {
        browser.click(By.cssSelector(
                ROW + " .btn-delete[aria-label='Delete sale of " + plantName + " to " + customer + "']"));
    }

    public List<String> rows(List<String> expectedCells) {
        return browser.textsWhenReady(ROW_CELLS, expectedCells);
    }

    public List<String> soldDates() {
        return browser.texts(ROW + " .sale-date");
    }

    public int rowCount() {
        return browser.texts(ROW).size();
    }

    public String emptyMessage() {
        return browser.text(testId("sales-empty"));
    }

    private void setDateInput(By locator, String isoDate) {
        WebElement input = browser.find(locator);
        JavascriptExecutor js = (JavascriptExecutor) ((WrapsDriver) input).getWrappedDriver();
        js.executeScript(
                "arguments[0].value = arguments[1];"
                        + "arguments[0].dispatchEvent(new Event('input', {bubbles: true}));"
                        + "arguments[0].dispatchEvent(new Event('change', {bubbles: true}));",
                input,
                isoDate);
    }
}
