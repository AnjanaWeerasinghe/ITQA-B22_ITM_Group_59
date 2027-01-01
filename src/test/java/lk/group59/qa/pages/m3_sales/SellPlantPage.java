package lk.group59.qa.pages.m3_sales;

import static lk.group59.qa.support.Browser.testId;

import java.util.List;
import lk.group59.qa.support.Browser;

/** Admin Sell Plant page: /admin/sales/new (SRS 6.5.2). */
public class SellPlantPage {

    private static final String PLACEHOLDER = "Select a plant";

    private final Browser browser;

    public SellPlantPage(Browser browser) {
        this.browser = browser;
    }

    public void open() {
        browser.open("/admin/sales/new");
        browser.find(testId("sell-plant-select"));
    }

    /** Returns the plant options offered in the dropdown, excluding the "Select a plant" placeholder. */
    public List<String> inStockPlantOptions() {
        return browser.options(testId("sell-plant-select")).stream()
                .filter(option -> !PLACEHOLDER.equals(option))
                .toList();
    }

    public void choosePlantByName(String plantName) {
        String matchingOption = inStockPlantOptions().stream()
                .filter(option -> option.startsWith(plantName + " (Stock: "))
                .findFirst()
                .orElseThrow(() -> new IllegalArgumentException(
                        "Plant '" + plantName + "' not found in Sell Plant dropdown: " + inStockPlantOptions()));
        browser.choose(testId("sell-plant-select"), matchingOption);
    }

    public void enterQuantity(String quantity) {
        browser.type(testId("sell-quantity"), quantity);
    }

    public void submit() {
        browser.click(testId("sell-submit"));
    }

    public String plantError() {
        return browser.text(testId("sell-plant-error"));
    }

    public boolean plantErrorIsRed() {
        return browser.isShownInRed(testId("sell-plant-error"));
    }

    public String quantityError() {
        return browser.text(testId("sell-quantity-error"));
    }

    public boolean quantityErrorIsRed() {
        return browser.isShownInRed(testId("sell-quantity-error"));
    }

    /** Used by M3-UI-15 to update a plant's price through the Edit Plant UI before re-checking Sales. */
    public void updatePlantPriceOnEditPage(int plantId, String newPrice) {
        browser.open("/admin/plants/edit/" + plantId);
        browser.type(testId("plant-price"), newPrice);
        browser.click(testId("plant-save"));
        browser.pathWhenReady("/admin/plants");
    }
}
