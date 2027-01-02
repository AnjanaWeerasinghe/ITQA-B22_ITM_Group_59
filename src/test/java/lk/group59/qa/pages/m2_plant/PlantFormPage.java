package lk.group59.qa.pages.m2_plant;

import static lk.group59.qa.support.Browser.testId;

import java.util.List;
import lk.group59.qa.support.Browser;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.Select;

/** Admin Add Plant (/admin/plants/add) and Edit Plant (/admin/plants/edit/{id}) pages (SRS 6.4.2). */
public class PlantFormPage {

    private final Browser browser;

    public PlantFormPage(Browser browser) {
        this.browser = browser;
    }

    public void openAdd() {
        browser.open("/admin/plants/add");
        browser.find(testId("plant-name"));
    }

    public void openEdit(int id) {
        browser.open("/admin/plants/edit/" + id);
        browser.find(testId("plant-name"));
    }

    public void enterName(String name) {
        browser.type(testId("plant-name"), name);
    }

    public void chooseCategory(String category) {
        browser.choose(testId("plant-category"), category);
    }

    public void enterPrice(String price) {
        browser.type(testId("plant-price"), price);
    }

    public void enterQuantity(String quantity) {
        browser.type(testId("plant-quantity"), quantity);
    }

    public void save() {
        browser.click(testId("plant-save"));
    }

    public void cancel() {
        browser.click(testId("plant-cancel"));
    }

    /** Returns selectable category options (excludes the empty placeholder option). */
    public List<String> categoryOptions() {
        WebElement dropdown = browser.find(testId("plant-category"));
        return new Select(dropdown).getOptions().stream()
                .filter(option -> {
                    String value = option.getDomAttribute("value");
                    return value != null && !value.isBlank();
                })
                .map(option -> option.getText().trim())
                .toList();
    }

    public String fieldError(String field) {
        return browser.text(testId("plant-" + field + "-error"));
    }

    public boolean fieldErrorIsRed(String field) {
        return browser.isShownInRed(testId("plant-" + field + "-error"));
    }
}
