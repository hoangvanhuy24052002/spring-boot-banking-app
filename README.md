# Spring Boot Banking App

An online banking web application built with **Java 17** and **Spring Boot 3**. Customers can manage checking, savings, credit card and loan accounts, move money between accounts and look up stock quotes. Administrators can review every account, refund purchases and close accounts.

This was built as a **3-person team project** for the CSIS 3275 course at Douglas College (New Westminster, BC, Canada) between October and December 2023. The sections below explain what the app does, how to run it and which parts I built.

Link: https://sb-banking-app-tau.vercel.app

---

## Screenshots

Each screenshot is followed by the page's URL, what you see, how to use it, and what the code does behind the scenes.

### 1. Sign in (`/login`)
<img src="docs/screenshots/login.png" alt="Sign-in page" width="700">

**What you see:** an email field, a password field, a **Signup** link and a **Login** button.

**How to use it:**
1. Enter the email and password of an existing account, for example `user@fake.com` / `password` (customer) or `admin@fake.com` / `password` (admin).
2. Click **Login**.
3. New users click **Signup** (`/register`) and fill in first name, last name, email and password. The new account always gets the role **USER**. Afterwards you're sent back to this page to log in.

**Behind the scenes:**
- Spring Security's form login posts the form to `/login`.
- `CustomUserDetailsService_group3` loads the user from the `USERS` table by email. `BCryptPasswordEncoder` compares the typed password with the stored hash, so plain-text passwords are never stored or compared.
- On success, `SuccessHandler_group3` reads the user's role and redirects:
  - **ADMIN** → `/admin-page`
  - **USER** → `/user-page`
  - anything else → `/error`
- Wrong credentials keep you on the login page.
- **Logout** (`/logout`) ends the session and returns you to `/login?logout`.

### 2. Customer dashboard (`/user-page`)
<img src="docs/screenshots/customer-dashboard.png" alt="Customer dashboard" width="700">

**What you see:** a top menu (**Accounts**, **Profile & Account Settings**, **Financial Advising**, **Logout**), a greeting with your email, and four panels.

| Panel | What it shows | Button |
|---|---|---|
| **Banking Accounts** | Each checking and savings account, plus the **Total** of their balances | **Open a Banking Account**: choose *Checking* (transfer limit $1,000) or *Savings* (transfer limit $2,000). New accounts start at $0. |
| **Credit Cards** | Each card, plus the **Total** owed across all cards | **Open a Credit Card**: choose *Cashback* (limit $3,000) or *Rewards* (limit $5,000). New cards start at $0. |
| **Loans** | Each loan, plus the **Total** still to repay | **Open a Loan**: choose *Car* (3% per year) or *Home* (7.5% per year), the amount and the term in years |
| **Transfer Money Between Accounts** | A *From Account* list, a *To Account* list and an *Amount* field | **Submit** |

**How a loan total is calculated:** simple interest, **total = amount + amount × rate × years**. For example, a $15,000 car loan over 4 years at 3% gives 15,000 + 1,800 = **$16,800**.

**Transfer rules**, from `UserController_group3.handleFormSubmission()` at `POST /user-page/transfer`:
- **Bank → bank:** the money leaves one account and arrives in the other. The app records a *sender* transaction and a *receiver* transaction.
- **Bank → credit card:** pays down the card.
- **Credit card → bank:** moves money from the card into a bank account, like a cash advance.
- **Credit card → credit card:** **blocked**, with the message *"It is forbidden to transfer between two credit accounts"*.
- **Same account on both sides:** **blocked**, with the message *"from and to accounts are the same"*.

Click any account to open its **transaction history** (`/user-page/banking/transactions`, `/credit/transactions` or `/loan/transactions`). From there, **Add transaction** records a deposit, withdrawal, purchase or payment.

This screenshot shows a brand-new customer, so every total is 0.0. Log in as `user@fake.com` to see sample accounts and transactions.

### 3. Edit profile (`/profile` → `/profileEdit`)
<img src="docs/screenshots/edit-profile.png" alt="User info edit form" width="700">

**What you see:** the *User Info Edit Form*, pre-filled with your current first name, last name, phone number, date of birth (date picker) and address.

**How to use it:**
1. In the top menu, click **Profile & Account Settings** (`/profile`) to see your details.
2. Click **Edit user information** to open this form (`POST /profileEdit`).
3. Change any field and click **Submit**.
4. You're sent back to `/profile` with the new details.

**Behind the scenes:** the form posts to `/change`. Spring binds the fields into a `User_group3` object, and `UserRepository_group3.updateProfile()` writes them to the `USERS` table. The logged-in user always comes from the Spring Security context, never from the form, so you can only edit your own profile.

*I built this page and its save flow.*

### 4. Stock lookup and investing (`/invest-page?credit_id=…`)
<img src="docs/screenshots/invest-stocks.png" alt="Stock search and buy shares page" width="700">

**What you see:** a *Search Stock* box with **Submit**, then a price box, a *Number of Shares* box and **BUY SHARES**.

**How to use it:**
1. In the top menu, click **Financial Advising**. The page opens linked to your **first credit card** (the `credit_id` in the URL). You need at least one card first.
2. Type a stock symbol, such as `IBM`, and click **Submit**.
3. The app shows the company's name, exchange and currency, and fills the price box with the latest price.
4. Enter a number of shares and click **BUY SHARES**.
5. You're returned to the dashboard. The card's balance has gone up by **price × shares**, and the card's history has a new **Purchase** transaction with the description *"Investment"*.

**Behind the scenes:** `InvestController_Cqu_81` calls the **Alpha Vantage** API twice with Spring's `RestTemplate`:
- `OVERVIEW` returns the company details.
- `GLOBAL_QUOTE` returns the price.

The API key comes from the `ALPHAVANTAGE_API_KEY` environment variable. Without one, it uses the public `demo` key, which only works for a few symbols. When the API's free limit is reached, the page shows *"API only allows 25 requests per day"*.

### 5. Admin dashboard (`/admin-page`)
<img src="docs/screenshots/admin-dashboard.png" alt="Admin dashboard" width="600">

**Who can open it:** only users with the **ADMIN** role. `SecurityConfig_group3` protects the URL with `hasAuthority("ADMIN")`, so a customer who types it in is refused.

**What you see:** four tables covering every account in the bank.

| Table | Columns | Actions |
|---|---|---|
| **List of Users** | ID, Email, Role (ADMIN/USER) | Terminate *(placeholder, not connected yet)* |
| **Banking Accounts** | ID, Holder ID (the owner's user ID), Type, Name, Balance | **Transactions**, **Terminate** |
| **Credit Card Accounts** | ID, Holder ID, Type, Credit Limit, Balance | **Transactions**, **Terminate** |
| **Loans** | ID, Holder ID, Loan Type, Amount, Rate, Loan Term, Total to be paid | **Transactions** |

**What the actions do:**
- **Transactions:** opens the account's full history. On a bank or credit card account, each purchase or withdrawal has a **Refund** button.
- **Refund on a bank account:** adds the amount back to the balance, marks the original transaction as refunded, and records a new **Refund** transaction.
- **Refund on a credit card:** takes the amount off the card's balance and marks the purchase as refunded.
- **Terminate on an account:** deletes it, but **only if its balance is 0 or less**. Accounts with money in them are left open.
- **Password Reset:** the link at the bottom (`/password`) lets the admin pick any user's email from a list and set a new password for them. The password must be typed twice, both entries must match, and it must be at least 8 characters. Otherwise the page shows *"Passwords do not match"* or *"Password must be at least 8 characters"*. The new password is stored as a BCrypt hash.

*I connected the transactions, refund and terminate buttons to their actions.*

### 6. H2 database console (`/h2-console`)
<img src="docs/screenshots/h2-console.png" alt="H2 console showing the BANKING table" width="600">

**What you see:** the database's tables on the left, an SQL box on the right, and the query results underneath. This screenshot shows `SELECT * FROM BANKING;`.

**How to use it:**
1. Open `/h2-console` and enter JDBC URL `jdbc:h2:mem:testdb`, user `sa` and password `password`.
2. Click a table name to insert a query.
3. Click **Run**.

**How the tables fit together:**

| Table | Key columns | Linked to |
|---|---|---|
| `USERS` | email, password (BCrypt hash), role, first/last name, phone, address | n/a |
| `BANKING` | balance, name, transfer_limit, type | `USER_ID` → `USERS` |
| `CREDIT` | balance, interest, name, transfer (the credit limit), type | `USER_ID` → `USERS` |
| `LOAN` | amount, loan_term, rate, total_to_be_paid, type | `USER_ID` → `USERS` |
| `BANKING_TRANS`, `CREDIT_TRANS`, `LOAN_TRANS` | type, amount, description, refunded | Each points to its account |

Each row in `BANKING` matches a row in the admin dashboard's *Banking Accounts* table. For example, row 3 (*Hoang van Huy*, Checking, 0.0, user 3) is the account opened in the customer screenshot. The database is **in-memory**, so restarting the app resets it to the demo data in `data.sql`.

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

### Run with Docker

```bash
docker build -t banking-app .
docker run -p 8080:8080 banking-app
```

In the container, the H2 console is turned off for safety, because it can run any SQL against the database.

### Live demo on Vercel

The app is deployed from the `Dockerfile` with Vercel's Container runtime:
1. On vercel.com, click **Add New → Project** and import this GitHub repository. Vercel detects the root `Dockerfile` and picks the **Container** preset.
2. Under **Environment Variables**, add `PORT` = `8080`. You can also add `ALPHAVANTAGE_API_KEY` for full stock data.
3. Click **Deploy**.

Because the database is in-memory, the demo resets to the sample data every time the app restarts. On Vercel this happens after a few minutes with no visitors, and the first visit after that takes a few seconds while Spring Boot starts.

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
- Check balances and transfer limits before a transfer goes through (right now any amount is accepted)
- Connect the admin's "Terminate" button for users (it is a placeholder today)
