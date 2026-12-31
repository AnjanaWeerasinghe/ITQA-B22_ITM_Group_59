package lk.group59.qa.support;

import java.net.URI;
import java.time.Duration;
import java.util.List;
import org.openqa.selenium.By;
import org.openqa.selenium.JavascriptExecutor;
import org.openqa.selenium.OutputType;
import org.openqa.selenium.TakesScreenshot;
import org.openqa.selenium.TimeoutException;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;
import org.openqa.selenium.support.Color;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.Select;
import org.openqa.selenium.support.ui.WebDriverWait;

/**
 * Chrome for one scenario. Page classes use these methods instead of calling Selenium directly.
 * Every method waits up to 10 seconds, so Thread.sleep is never needed.
 */
public class Browser {

    private static final Duration TIMEOUT = Duration.ofSeconds(10);
    private WebDriver driver;

    /** Finds an element by its data-testid name. */
    public static By testId(String name) {
        return By.cssSelector("[data-testid='" + name + "']");
    }

    public void start() {
        ChromeOptions options = new ChromeOptions();
        options.addArguments("--window-size=1366,900");
        if (Boolean.parseBoolean(Config.get("headless"))) {
            options.addArguments("--headless=new");
        }
        driver = new ChromeDriver(options);
    }

    public void quit() {
        if (driver != null) {
            driver.quit();
        }
    }

    public byte[] screenshot() {
        return ((TakesScreenshot) driver).getScreenshotAs(OutputType.BYTES);
    }

    // ---- Doing things --------------------------------------------------------------------

    public void open(String path) {
        driver.get(Config.get("base.url") + path);
    }

    public WebElement find(By element) {
        return waiting().until(ExpectedConditions.visibilityOfElementLocated(element));
    }

    public void click(By element) {
        WebElement target = find(element);
        run("arguments[0].scrollIntoView({block: 'center', behavior: 'instant'})", target);
        waiting().until(ExpectedConditions.elementToBeClickable(target)).click();
    }

    public void type(By field, String text) {
        WebElement target = find(field);
        target.clear();
        target.sendKeys(text);
    }

    /** Chooses an option in a dropdown by its visible text. */
    public void choose(By dropdown, String option) {
        waiting().until(d -> options(dropdown).contains(option));
        new Select(find(dropdown)).selectByVisibleText(option);
    }

    // ---- Reading things ------------------------------------------------------------------

    public String text(By element) {
        return find(element).getText().trim();
    }

    public List<String> options(By dropdown) {
        return new Select(find(dropdown)).getOptions().stream().map(option -> option.getText().trim()).toList();
    }

    public boolean isShownInRed(By element) {
        java.awt.Color color = Color.fromString(find(element).getCssValue("color")).getColor();
        return color.getRed() > 150 && color.getGreen() < 100 && color.getBlue() < 100;
    }

    /** Texts of all elements that match the CSS selector, for example every ".plant-name" in a table. */
    @SuppressWarnings("unchecked")
    public List<String> texts(String css) {
        return (List<String>) run(
                "return Array.from(document.querySelectorAll(arguments[0])).map(e => e.innerText.trim())", css);
    }

    /** Waits until the texts match, then returns what is on the page (so the test can compare and report). */
    public List<String> textsWhenReady(String css, List<String> expected) {
        waitQuietly(() -> texts(css).equals(expected));
        return texts(css);
    }

    /** Path of the current page without the query, for example /admin/categories. */
    public String pathWhenReady(String expected) {
        waitQuietly(() -> path().equals(expected));
        return path();
    }

    /** Waits until a list page has replaced its "Loading" row with real data. */
    public void waitUntilLoaded() {
        waiting().until(d -> (Boolean) run(
                "const m = document.querySelector('main'); return !!m && !m.textContent.includes('Loading')"));
    }

    // ---- Helpers -------------------------------------------------------------------------

    private String path() {
        return URI.create(driver.getCurrentUrl()).getPath();
    }

    private Object run(String script, Object... arguments) {
        return ((JavascriptExecutor) driver).executeScript(script, arguments);
    }

    private WebDriverWait waiting() {
        return new WebDriverWait(driver, TIMEOUT);
    }

    private void waitQuietly(java.util.function.BooleanSupplier condition) {
        try {
            waiting().until(d -> condition.getAsBoolean());
        } catch (TimeoutException ignored) {
            // The caller compares the values and gives a clearer message than a timeout.
        }
    }
}
