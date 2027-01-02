package lk.group59.qa.pages.m2_plant;

import static lk.group59.qa.support.Browser.testId;

import java.util.List;
import lk.group59.qa.support.Browser;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

/** Admin Plant List page: /admin/plants (SRS 6.4.1). */
public class PlantListPage {

    private static final String ROW = "[data-testid='plants-table'] tbody tr[data-id]";

    private final Browser browser;

    public PlantListPage(Browser browser) {
        this.browser = browser;
    }

    public void open() {
        browser.open("/admin/plants");
        browser.waitUntilLoaded();
    }

    public void search(String text) {
        browser.type(testId("plant-search"), text);
        browser.click(testId("plant-search-button"));
        browser.waitUntilLoaded();
    }

    /** SRS v2.2 section 2.4: the filter applies as soon as an option is chosen. */
    public void filterByCategory(String option) {
        browser.choose(testId("plant-category-filter"), option);
        browser.waitUntilLoaded();
    }

    public void clickDelete(String plantName) {
        browser.click(By.cssSelector(ROW + " .btn-delete[aria-label='Delete " + plantName + "']"));
    }

    public String addButtonText() {
        return browser.text(testId("add-plant"));
    }

    public String emptyMessage() {
        return browser.text(testId("plants-empty"));
    }

    public List<String> plantNames(List<String> expected) {
        return browser.textsWhenReady(ROW + " .plant-name", expected);
    }

    public List<String> currentPlantNames() {
        return browser.texts(ROW + " .plant-name");
    }

    public int rowCount() {
        return browser.texts(ROW).size();
    }

    public int editButtonCount() {
        return browser.texts(ROW + " .btn-edit").size();
    }

    public int deleteButtonCount() {
        return browser.texts(ROW + " .btn-delete").size();
    }

    public String categoryOf(String plantName) {
        return rowFor(plantName).findElement(By.cssSelector(".plant-category")).getText().trim();
    }

    public String priceOf(String plantName) {
        return rowFor(plantName).findElement(By.cssSelector(".plant-price")).getText().trim();
    }

    public String quantityTextOf(String plantName) {
        return rowFor(plantName).findElement(By.cssSelector(".plant-quantity")).getText().trim();
    }

    /** Checks whether a "Low" badge is shown anywhere inside the plant's row. */
    public boolean hasLowBadge(String plantName) {
        WebElement row = rowFor(plantName);
        return row.findElements(By.cssSelector(".badge, .low-stock, .badge-low, span")).stream()
                .map(element -> element.getText().trim())
                .anyMatch("Low"::equals);
    }

    public List<String> columnTexts(String column) {
        return browser.texts(ROW + " .plant-" + column);
    }

    private WebElement rowFor(String plantName) {
        browser.find(By.cssSelector(ROW));
        return browser.find(By.cssSelector("[data-testid='plants-table']")).findElements(By.cssSelector("tbody tr[data-id]"))
                .stream()
                .filter(row -> row.findElement(By.cssSelector(".plant-name")).getText().trim().equals(plantName))
                .findFirst()
                .orElseThrow(() -> new AssertionError(
                        "Plant '" + plantName + "' not found in Plant List. Visible plants: " + currentPlantNames()));
    }
}
