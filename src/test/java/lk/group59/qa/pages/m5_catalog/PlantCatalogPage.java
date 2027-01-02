package lk.group59.qa.pages.m5_catalog;

import static lk.group59.qa.support.Browser.testId;

import java.util.List;
import lk.group59.qa.support.Browser;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.Color;

/** Client App Plant Catalog page (/client/plants). */
public class PlantCatalogPage {

    private final Browser browser;

    public PlantCatalogPage(Browser browser) {
        this.browser = browser;
    }

    public void open() {
        browser.open("/client/plants");
        browser.waitUntilLoaded();
    }

    public List<String> plantNames() {
        browser.waitUntilLoaded();
        return browser.texts(".plant-card .plant-name");
    }

    public List<String> plantNamesWhenReady(List<String> expected) {
        return browser.textsWhenReady(".plant-card .plant-name", expected);
    }

    public int cardCount() {
        browser.waitUntilLoaded();
        return browser.texts(".plant-card").size();
    }

    public boolean everyCardHasDetails() {
        browser.waitUntilLoaded();
        int count = cardCount();
        return count > 0
                && browser.texts(".plant-card .plant-name").size() == count
                && browser.texts(".plant-card .plant-category").size() == count
                && browser.texts(".plant-card .plant-price").size() == count
                && browser.texts(".plant-card .stock-badge").size() == count
                && browser.texts(".plant-card .btn-buy").size() == count;
    }

    public String priceOf(String plantName) {
        return card(plantName).findElement(By.cssSelector(".plant-price")).getText().trim();
    }

    public String badgeTextOf(String plantName) {
        return card(plantName).findElement(By.cssSelector(".stock-badge")).getText().trim();
    }

    public String badgeColorOf(String plantName) {
        String cssBg = card(plantName).findElement(By.cssSelector(".stock-badge")).getCssValue("background-color");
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

    public boolean buyButtonEnabled(String plantName) {
        return card(plantName).findElement(By.cssSelector(".btn-buy")).isEnabled();
    }

    public void clickBuy(String plantName) {
        browser.click(By.xpath(
                "//div[contains(@class,'plant-card')][.//a[contains(@class,'plant-name') and normalize-space()='"
                        + plantName + "']]//button[contains(@class,'btn-buy')]"));
    }

    public List<String> categoryFilterOptions() {
        return browser.options(testId("catalog-category-filter"));
    }

    public void filterByCategory(String optionText) {
        browser.choose(testId("catalog-category-filter"), optionText);
    }

    private WebElement card(String plantName) {
        browser.waitUntilLoaded();
        return browser.find(By.xpath(
                "//div[contains(@class,'plant-card')][.//a[contains(@class,'plant-name') and normalize-space()='"
                        + plantName + "']]"));
    }
}
