package lk.group59.qa.pages.m3_sales;

import static lk.group59.qa.support.Browser.testId;

import java.time.Duration;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import lk.group59.qa.support.Browser;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.WrapsDriver;
import org.openqa.selenium.support.ui.WebDriverWait;

/** Admin Dashboard page: /admin/dashboard (SRS 6.2). */
public class DashboardPage {

    private static final Pattern SUMMARY_TOTAL = Pattern.compile("of\\s+([\\d,]+)\\s+");

    private final Browser browser;

    public DashboardPage(Browser browser) {
        this.browser = browser;
    }

    public void open() {
        browser.open("/admin/dashboard");
        WebElement mainStat = browser.find(testId("dashboard-main-categories"));
        WebDriver driver = ((WrapsDriver) mainStat).getWrappedDriver();
        new WebDriverWait(driver, Duration.ofSeconds(10))
                .until(d -> !"…".equals(mainStat.getText().trim()));
    }

    public String mainCategories() {
        return browser.text(testId("dashboard-main-categories"));
    }

    public String subCategories() {
        return browser.text(testId("dashboard-sub-categories"));
    }

    public String totalPlants() {
        return browser.text(testId("dashboard-total-plants"));
    }

    public String lowStock() {
        return browser.text(testId("dashboard-low-stock"));
    }

    public String totalSales() {
        return browser.text(testId("dashboard-total-sales"));
    }

    public String totalRevenue() {
        return browser.text(testId("dashboard-total-revenue"));
    }

    public String totalUsers() {
        return browser.text(testId("dashboard-total-users"));
    }

    public String activeUsers() {
        return browser.text(testId("dashboard-active-users"));
    }

    public String inactiveUsers() {
        return browser.text(testId("dashboard-inactive-users"));
    }

    /** Opens an Admin list page (/admin/categories, /admin/plants, /admin/sales, /admin/users) and reads its total. */
    public int readTotalFromListPage(String path) {
        browser.open(path);
        browser.waitUntilLoaded();
        String summary = browser.text(testId("list-summary"));
        Matcher matcher = SUMMARY_TOTAL.matcher(summary);
        if (!matcher.find()) {
            throw new IllegalStateException("Could not parse total from list summary '" + summary + "' on " + path);
        }
        return Integer.parseInt(matcher.group(1).replace(",", ""));
    }
}
