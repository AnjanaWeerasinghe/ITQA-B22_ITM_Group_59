package lk.group59.qa.pages.m1_category;

import static lk.group59.qa.support.Browser.testId;

import java.util.List;
import lk.group59.qa.support.Browser;

/** Add Category page (/admin/categories/add) and Edit Category page (/admin/categories/edit/{id}) */
public class CategoryFormPage {

    private final Browser browser;

    public CategoryFormPage(Browser browser) {
        this.browser = browser;
    }

    public void openAdd() {
        browser.open("/admin/categories/add");
    }

    public void openEdit(int id) {
        browser.open("/admin/categories/edit/" + id);
    }

    public void enterName(String name) {
        browser.type(testId("category-name"), name);
    }

    public void chooseParent(String parent) {
        browser.choose(testId("category-parent"), parent);
    }

    public void save() {
        browser.click(testId("category-save"));
    }

    public void cancel() {
        browser.click(testId("category-cancel"));
    }

    public String nameError() {
        return browser.text(testId("category-name-error"));
    }

    public boolean nameErrorIsRed() {
        return browser.isShownInRed(testId("category-name-error"));
    }

    public List<String> parentOptions() {
        return browser.options(testId("category-parent"));
    }

    public String notFoundMessage() {
        return browser.text(testId("category-not-found"));
    }
}
