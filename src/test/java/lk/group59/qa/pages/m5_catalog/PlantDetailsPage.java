package lk.group59.qa.pages.m5_catalog;

import static lk.group59.qa.support.Browser.testId;

import lk.group59.qa.support.Browser;
import org.openqa.selenium.support.Color;

/** Client App Plant Details page (/client/plants/{id}). */
public class PlantDetailsPage {

    private final Browser browser;

    public PlantDetailsPage(Browser browser) {
        this.browser = browser;
    }

    public void open(int plantId) {
        browser.open("/client/plants/" + plantId);
        // Note: the hidden #loading element keeps the text "Loading…" in main.textContent,
        // so wait directly for the details card instead of Browser.waitUntilLoaded().
        browser.find(testId("plant-details"));
    }

    public String name() {
        return browser.text(testId("plant-name"));
    }

    public String categoryPath() {
        return browser.text(testId("plant-category"));
    }

    public String price() {
        return browser.text(testId("plant-price"));
    }

    public String badgeText() {
        return browser.text(testId("stock-badge"));
    }

    public String badgeColor() {
        String cssBg = browser.find(testId("stock-badge")).getCssValue("background-color");
        java.awt.Color color = Color.fromString(cssBg).getColor();
        int r = color.getRed();
        int g = color.getGreen();
        int b = color.getBlue();
        if (r > 180 && g < 100 && b < 100) {
            return "red";
        }
        if (r > 200 && g >= 90 && g <= 170 && b < 80) {
            return "orange";
        }
        if (g > 100 && r < 80) {
            return "green";
        }
        return "rgb(" + r + "," + g + "," + b + ")";
    }

    public boolean buyButtonEnabled() {
        return browser.find(testId("buy-button")).isEnabled();
    }

    public void clickBackToCatalog() {
        browser.click(testId("back-to-catalog"));
    }
}
