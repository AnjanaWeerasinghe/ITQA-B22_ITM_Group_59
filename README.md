# QA Training App - Test Automation (Group 59)

Automated versions of our 180 manual test cases for the QA Training App (SRS v2.2), written with
Cucumber, Selenium and REST Assured in Java 21.

| Module | Folder and package | Branch | Tag |
| --- | --- | --- | --- |
| Category Management | `m1_category` | `m1-category` | `@M1` |
| Plant Management | `m2_plant` | `m2-plant` | `@M2` |
| Sales Management and Dashboard | `m3_sales` | `m3-sales` | `@M3` |
| User Management and access rules | `m4_users` | `m4-users` | `@M4` |
| Registration, Navigation, Catalog, Details | `m5_catalog` | `m5-catalog` | `@M5` |
| Buy Plant and My Purchases | `m6_purchases` | `m6-purchases` | `@M6` |

## Before the first run

You need a Java 21 **JDK**, Google Chrome, MySQL 8 and the QA Training App. Maven and ChromeDriver are
downloaded automatically.

1. Create a separate test database. **The tests delete everything in it before every scenario**, so never
   use `qa_training_app`, which holds our bug evidence.

   ```sql
   CREATE DATABASE IF NOT EXISTS qa_training_app_test;
   CREATE USER IF NOT EXISTS 'qa_user'@'%' IDENTIFIED BY 'replace-with-local-test-password';
   GRANT ALL PRIVILEGES ON qa_training_app_test.* TO 'qa_user'@'%';
   ```

   Replace `replace-with-local-test-password` with the same local test password used by
   `application.yml` and `src/test/resources/config.properties`. `CREATE USER IF NOT EXISTS` does not
   change the password of an account that already exists.

2. Start the app on that database, from the folder that holds `qa-training-app.jar` and `application.yml`:

   ```
   java -jar qa-training-app.jar "--spring.datasource.url=jdbc:mysql://localhost:3306/qa_training_app_test?serverTimezone=UTC&allowPublicKeyRetrieval=true&useSSL=false"
   ```

3. If your port, database user or password is different, change `application.yml` and
   `src/test/resources/config.properties` on your own computer as needed; do not commit local changes.

## Running tests

Keep the quotation marks. On a Mac, use `./mvnw` instead of `.\mvnw`.

| To run | Command |
| --- | --- |
| Setup check (run this first) | `.\mvnw test "-Dcucumber.filter.tags=@smoke"` |
| One test | `.\mvnw test "-Dcucumber.filter.tags=@M1-API-02"` |
| One module | `.\mvnw test "-Dcucumber.filter.tags=@M1"` |
| Only its UI tests | `.\mvnw test "-Dcucumber.filter.tags=@M1 and @UI"` |
| Everything | `.\mvnw test` |

Add `-Dheadless=true` to run Chrome without a window. The report is `target/cucumber-report.html`, with a
screenshot for each failed UI test.

## Jenkins

The root `Jenkinsfile` runs the M4 API scenarios against `qa_training_app_test`. Configure the Jenkins agent
with JDK 21, MySQL 8, and the test database/user from the setup above. Add a Jenkins **Username with password**
credential with ID `qa-training-test-db`, using the local `qa_user` account. The pipeline starts the app with
an explicit test-database URL and stops it after the run.

The app JAR is not committed to this repository. When starting a build, set the `QA_APP_JAR` parameter to a
path where `qa-training-app.jar` is available on the Jenkins agent. Builds are serialized because each test
scenario resets the test database. Configure a Jenkins Pipeline job from SCM to use the root `Jenkinsfile`;
configure a webhook or another build trigger if runs should start automatically on changes.

## Shared steps

Use these before writing your own. Two steps with the same sentence stop the whole run.

**Prepare data** (`steps/shared/DataSteps.java`). IDs start from 1, in the order of the rows.

```gherkin
Given these categories exist:
  | name      | parent |
  | Indoor    |        |
  | Succulent | Indoor |
And these plants exist:
  | name        | category  | price  | quantity |
  | Snake Plant | Succulent | 150.00 | 10       |
And client "nimal_06" is registered
And client "nimal_06" is inactive
And client "nimal_06" bought 2 of "Snake Plant"
And the Admin sold 1 of "Snake Plant"
And the stock of "Snake Plant" is set to 4
And sale 1 was made at "2026-11-15 06:00:00" UTC
Then the number of categories is 2
```

The last one also works for `plants`, `sales` and `users`.

**API tests** (`steps/shared/ApiSteps.java`). Send as `Admin`, `Client` (the `user` account) or `Guest` (no token).

```gherkin
Given client "nimal_06" has logged in through the API
When the saved token is used to GET "/api/client/purchases"
When Admin sends GET "/api/admin/categories/1"
When Admin sends POST "/api/admin/categories" with body:
  """
  {"name": "Indoor", "parentId": null}
  """
Then the status code is 201
And the response contains:
  | data.name     | Indoor |
  | data.parentId | null   |
And the response has no "errors" field
```

**UI tests** (`steps/shared/UiSteps.java`)

```gherkin
Given admin is logged in to the Admin App
And "user" is logged in to the Client App
When I open "/admin/plants"
And I go to page 2
And I confirm the dialog
And I cancel the dialog
Then the dialog asks 'Are you sure you want to delete the category "Cactus"?'
And the page shows the message "Category deleted successfully"
And I am on the page "/admin/categories"
And the list summary is "Showing 1–10 of 12 categories"
```

## Rules

- Expected results come from the SRS, not from the app. If a test fails because of a real bug, keep it and add
  the bug tag, for example `@BUG-004`.
- Tag each scenario with its test ID, for example `@M1-UI-07`. Put `@M1` and `@UI` or `@API` above `Feature:`.
- Change only your own module's folders: `features/`, `steps/` and `pages/`. Agree on changes to shared files first.
- Do not use `Thread.sleep`. The methods in `support/Browser.java` already wait.
- Do not start two test runs on the same database.
