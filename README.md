# Spring Boot Banking App

An online banking web application built with **Java 17** and **Spring Boot 3**. Customers can manage checking, savings, credit card and loan accounts, move money between accounts and look up stock quotes. Administrators can review every account, refund purchases and close accounts.

This was built as a **3-person team project** for the CSIS 3275 course at Douglas College (New Westminster, BC, Canada) between October and December 2023. The sections below explain what the app does, how to run it and which parts I built.

---

## Screenshots

| Sign in | Customer dashboard |
|---|---|
| ![Sign-in page](docs/screenshots/login.png) | ![Customer dashboard with accounts, credit cards, loans and transfers](docs/screenshots/customer-dashboard.png) |
| **Edit profile** | **Stock lookup and investing** |
| ![User info edit form](docs/screenshots/edit-profile.png) | ![Stock search and buy shares page](docs/screenshots/invest-stocks.png) |

**Admin dashboard.** Every user, bank account, credit card and loan in one place, with transaction, refund and terminate actions:

<img src="docs/screenshots/admin-dashboard.png" alt="Admin dashboard" width="600">

**H2 database console.** The in-memory tables behind the app (`USERS`, `BANKING`, `CREDIT`, `LOAN` and their `_TRANS` transaction tables):

<img src="docs/screenshots/h2-console.png" alt="H2 console showing the BANKING table" width="600">

---

## Features

**Authentication and security**
- Registration, login and logout with **Spring Security** and form-based login
- Passwords hashed with **BCrypt**
- Role-based access control (`ADMIN` and `USER`). After login, a custom success handler sends each role to its own dashboard.
- Password reset with validation (passwords must match and be at least 8 characters)

**Customer dashboard**
- View checking, savings, credit card and loan accounts with balances and totals
- Open new bank accounts, credit cards and loans
- Transaction history for every account type, plus an "add transaction" page (deposits, withdrawals, purchases and payments)
- Transfer money between your own accounts, with rule checks (for example, no transfers between two credit cards)
- User profile page, with editing of personal details
- Stock lookup and "invest with credit card" using the **Alpha Vantage** market data API

**Admin dashboard**
- View every user, bank account, credit card and loan in one place
- Open any account's transactions
- Refund purchases and withdrawals
- Close (terminate) customer accounts

---

## Tech stack

| Layer | Technology |
|---|---|
| Language | Java 17 |
| Framework | Spring Boot 3.1 (Spring MVC, Spring Security, Spring Data JPA, Bean Validation) |
| Persistence | Hibernate / JPA with an H2 in-memory database |
| Views | Thymeleaf, Bootstrap 4, HTML, CSS |
| External API | Alpha Vantage (stock quotes) via `RestTemplate` |
| Testing | JUnit 5, Spring Boot Test, Selenium WebDriver (UI test) |
| Build | Maven |

---

## Architecture

The app follows a layered Spring MVC structure, organised by feature:

```
src/main/java/com/csis3275
├── login/        # users, registration, Spring Security config, password reset, profile
│   ├── config/       SecurityConfig_group3        – security filter chain, BCrypt, role rules
│   ├── controller/   UserController_group3, PasswordController_group3
│   ├── service/      UserDetailsService, success handler, user service
│   ├── repositories/ UserRepository_group3        – Spring Data JPA
│   └── model/        User_group3, form DTOs
├── banking/      # checking and savings accounts and their transactions
├── Credit/       # credit card accounts and their transactions
├── loan/         # loans and loan transactions
└── investment/   # stock lookup through the Alpha Vantage API
```

Each feature module has its own **JPA entities**, **repository interfaces**, a **service layer** and **controllers**, and the controllers render **Thymeleaf** templates from `src/main/resources/templates`.

---

## Getting started

**Requirements:** Java 17 or newer. Maven is optional, because the Maven wrapper is included.

```bash
git clone <this-repo-url>
cd <repo-folder>

# Windows
mvnw.cmd spring-boot:run

# macOS / Linux
./mvnw spring-boot:run
```

Then open **http://localhost:8080**.

### Demo accounts

| Role | Email | Password |
|---|---|---|
| Admin | `admin@fake.com` | `password` |
| Customer | `user@fake.com` | `password` |

The customer account is pre-loaded with sample checking, savings, credit card and loan accounts and some transactions.

### How to use the app

**As a customer** (`user@fake.com` / `password`):
1. Open **http://localhost:8080/login**, sign in, and you land on the **customer dashboard** (`/user-page`).
2. **Banking Accounts, Credit Cards and Loans** each show a total. Click an account to see its **transaction history**, or use **Open a Banking Account / Credit Card / Loan** to create a new one.
3. **Transfer Money Between Accounts:** choose a *From* and a *To* account, enter an amount and click **Submit**. Some transfers are refused on purpose, for example from one credit card to another.
4. **Profile & Account Settings** opens the edit form for your name, phone number, date of birth and address.
5. **Financial Advising** opens the stock page. Search a symbol (`IBM` works with the demo key), then enter a number of shares and click **Buy Shares**. The purchase is charged to the chosen credit card.
6. Click **Logout** when you're done.

**As an admin** (`admin@fake.com` / `password`):
1. Sign in at **/login**. Admins are sent to the **Admin Dashboard** (`/admin-page`). A customer who tries to open this page is refused.
2. The **List of Users** shows each user's email and role. **Banking Accounts**, **Credit Card Accounts** and **Loans** list every account with its holder and balance.
3. **Transactions** opens that account's history, where purchases and withdrawals can be **refunded**.
4. **Terminate** closes a user or an account.

**Sign up:** on the sign-in page, click **Signup** to register a new customer. The password is stored as a BCrypt hash, which you can check in the `USERS` table in the H2 console.

### Database console

The app uses an in-memory H2 database, so the data resets on every restart. You can inspect it at **http://localhost:8080/h2-console**:
- JDBC URL: `jdbc:h2:mem:testdb`
- User: `sa`
- Password: `password`

### Stock lookup (optional)

The investment page calls the Alpha Vantage API. Get a free key at https://www.alphavantage.co/support/#api-key and set it as an environment variable before starting the app:

```bash
# Windows (PowerShell)
$env:ALPHAVANTAGE_API_KEY="your-key"

# macOS / Linux
export ALPHAVANTAGE_API_KEY=your-key
```

Without a key, the app falls back to Alpha Vantage's public `demo` key, which only returns data for a few symbols.

### Tests

```bash
./mvnw test
```

`FormTest` is a Selenium UI test. It needs Firefox installed and the app running on port 8080.

---

## My contributions

I worked on this project as a junior member of the team, alongside two senior teammates. I built:

- **User profile:** the profile page and the edit-profile form, including saving the updated user details through the service layer
- **Transaction pages:** the transaction list and "add transaction" pages for bank and credit card accounts
- **Loan transactions:** the `LoanTrans_group3` JPA entity, its controller and its transaction view
- **Admin dashboard wiring:** connected the admin tables to the transactions, refund and close-account actions for bank and credit card accounts

I also pair-programmed with my teammates on other features. Some of that work was committed from their machines and branches, so it appears under their names in the commit history.

## Team

- **Hoang Van Huy** ([@hoangvanhuy24052002](https://github.com/hoangvanhuy24052002))
- **Trevor Fawcett** ([@TrevorFawcett](https://github.com/TrevorFawcett))
- **CQuintro** ([@CQuintro](https://github.com/CQuintro))

The original team repository is [TrevorFawcett/CSIS3275_Group3_project](https://github.com/TrevorFawcett/CSIS3275_Group3_project). This copy keeps the full commit history.

---

## What I would improve next

- Move from H2 to PostgreSQL with a persistent database
- Use `BigDecimal` instead of `float` for money values
- Restrict admin-only actions (refunds, closing accounts) to the `ADMIN` role at the URL level
- Add unit tests for the service layer with JUnit and Mockito
- Containerise the app with Docker and deploy a live demo
