package lk.group59.qa.pages.m1_category;

import static lk.group59.qa.support.Browser.testId;

import java.util.List;
import lk.group59.qa.support.Browser;
import org.openqa.selenium.By;

/** Category List page: /admin/categories */
public class CategoryListPage {

    /** What the Parent column shows for a main category. */
    public static final String NO_PARENT = "—";

    private static final String ROW = "[data-testid='categories-table'] tbody tr[data-id]";

    private final Browser browser;

    public CategoryListPage(Browser browser) {
        this.browser = browser;
    }

    public void open() {
        browser.open("/admin/categories");
        browser.waitUntilLoaded();
    }

    public void search(String text) {
        browser.type(testId("category-search"), text);
        browser.click(testId("category-search-button"));
    }

    /** The list is filtered as soon as an option is chosen. */
    public void filterByParent(String parent) {
        browser.choose(testId("category-parent-filter"), parent);
    }

    /** column is id, name or parent. A second click on the same column reverses the order. */
    public void clickSortHeader(String column) {
        browser.click(By.cssSelector("[data-testid='categories-table'] th[data-sort='" + column + "'] button"));
    }

    public String sortDirection(String column) {
        return browser.find(By.cssSelector("[data-testid='categories-table'] th[data-sort='" + column + "']"))
                .getDomAttribute("aria-sort");
    }

    public void clickDelete(String category) {
        browser.click(By.cssSelector(ROW + " .btn-delete[aria-label='Delete " + category + "']"));
    }

    public String addButtonText() {
        return browser.text(testId("add-category"));
    }

    public String emptyMessage() {
        return browser.text(testId("categories-empty"));
    }

    public List<String> ids(List<String> expected) {
        return browser.textsWhenReady(ROW + " td:first-child", expected);
    }

    /** Name and parent of every row, in the order shown: Indoor, —, Succulent, Indoor, ... */
    public List<String> namesAndParents(List<String> expected) {
        return browser.textsWhenReady(ROW + " .category-name, " + ROW + " .category-parent", expected);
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
}
