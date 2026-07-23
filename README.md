# PhsarNote

> A simple, offline-first business notebook for Cambodian small sellers.

## 1. Project Overview

PhsarNote helps market sellers, home businesses, and small shop owners record daily sales, expenses, products, stock, customers, and debts without needing an internet connection.

The app should feel as simple as using a paper notebook, while making totals, balances, and basic reports automatic.

### Product summary

| Item                 | Description                                                                    |
| -------------------- | ------------------------------------------------------------------------------ |
| Product name         | PhsarNote                                                                      |
| Platform             | Android and iOS                                                                |
| Framework            | Flutter                                                                        |
| Data storage         | Local SQLite database                                                          |
| Internet requirement | None                                                                           |
| Primary users        | Market sellers, home businesses, and small shop owners                         |
| Languages            | Khmer and English                                                              |
| Currencies           | Cambodian riel (KHR) and US dollar (USD)                                       |
| Main value           | Record and understand a small business without complicated accounting software |

## 2. Product Goals

- Make recording a sale possible in a few taps.
- Work fully offline with no account or sign-in.
- Help users understand daily income, expenses, profit, stock, and unpaid debt.
- Support both KHR and USD with a manually configured exchange rate.
- Keep the interface clean enough for non-technical users.
- Store all business information privately on the user's device.

## 3. Non-Goals for the First Version

The first version will not include:

- Online accounts or cloud synchronization
- Multi-device collaboration
- Online payment processing
- Bank integration
- Advanced accounting or tax calculation
- Employee roles and permissions
- Supplier ordering
- E-commerce or delivery management
- AI-generated business advice

These can be considered only after the offline MVP is stable.

## 4. Target Users

### Primary user

A small seller who currently uses a paper notebook, calculator, or chat messages to track business activity.

### Common user needs

- Quickly record what was sold
- Know how much was earned today
- Record daily business expenses
- Remember which customers still owe money
- Know which products are running low
- Review simple weekly or monthly results
- Keep records even when mobile data is unavailable

## 5. Core Features

### 5.1 Home Dashboard

The dashboard gives a short summary of the business.

- Today's sales
- Today's expenses
- Estimated profit
- Unpaid customer debt
- Low-stock product count
- Recent activity
- Quick actions for **New Sale**, **Add Expense**, and **Add Debt**
- Currency display based on the user's preferred currency

The dashboard should show only useful information. Avoid large charts, promotional cards, long descriptions, and unnecessary decoration.

### 5.2 Sales

- Create a sale with one or more products
- Search or select products
- Change quantity and selling price
- Add a custom item that is not saved in inventory
- Apply a simple fixed or percentage discount
- Select payment status:
  - Paid
  - Partially paid
  - Unpaid
- Select or create a customer when credit is used
- Add an optional note
- Save the sale with date and time
- Automatically reduce product stock
- View, search, filter, edit, or cancel previous sales
- Show a simple sale receipt summary
- Share or export a receipt as an image or PDF in a later release

### 5.3 Products and Inventory

- Create, edit, archive, and search products
- Product information:
  - Name
  - Optional photo
  - SKU or product code
  - Category
  - Cost price
  - Selling price
  - Current stock
  - Low-stock threshold
  - Unit such as item, box, bottle, kilogram, or custom unit
- Increase or decrease stock manually
- Record the reason for a stock adjustment
- Show low-stock products
- Keep archived products in old transaction records

### 5.4 Expenses

- Add an expense quickly
- Expense information:
  - Amount
  - Currency
  - Category
  - Date and time
  - Optional note
- Default categories:
  - Stock purchase
  - Transport
  - Rent
  - Utilities
  - Food
  - Other
- Create custom categories
- View, search, filter, edit, and delete expenses

### 5.5 Customers and Debt

- Create and search customers
- Customer information:
  - Name
  - Phone number
  - Optional note
- View total unpaid balance for each customer
- Record debt created from a sale
- Record a manual debt when no sale is involved
- Record full or partial repayments
- View a clear debt and repayment timeline
- Mark a debt as settled
- Optional local repayment reminder

Debt should always be shown as a transaction history. Editing the total directly should not be allowed.

### 5.6 Reports

Keep reports simple and useful:

- Today, this week, this month, or custom date range
- Total sales
- Total expenses
- Estimated gross profit
- Paid, partially paid, and unpaid sales
- Best-selling products
- Low-stock products
- Outstanding customer debt
- Daily sales trend

Profit is an estimate:

```text
Estimated gross profit =
Sales revenue - Cost of goods sold - Recorded expenses
```

The app must explain that this is not a formal accounting or tax report.

### 5.7 Search and Activity

- Global search for products, customers, sales, and expenses
- Recent activity timeline
- Filters by date, status, category, and currency
- Empty states with one clear action

### 5.8 Settings

- Khmer or English language
- Default currency: KHR or USD
- Manual KHR/USD exchange rate
- Business name
- Optional business phone and address
- Light, dark, or system theme
- App lock using PIN or device biometrics
- Local notification preferences
- Export backup
- Restore backup
- Export records to CSV
- Clear all data with confirmation
- About and app version

## 6. Navigation Structure

Use four main bottom-navigation destinations:

1. **Home**
2. **Sales**
3. **Products**
4. **More**

The **More** screen contains:

- Expenses
- Customers and debt
- Reports
- Backup and restore
- Settings

The primary floating action button opens a compact action sheet:

- New sale
- Add expense
- Add debt
- Add product

## 7. Screen List

### Onboarding

1. Welcome
2. Choose language
3. Enter business name
4. Choose default currency
5. Set exchange rate

Onboarding should take less than one minute and must not require an account.

### Main screens

1. Home dashboard
2. Sales history
3. New sale
4. Sale details
5. Products
6. Product details
7. Add or edit product
8. Stock adjustment
9. Expenses
10. Add or edit expense
11. Customers
12. Customer details
13. Add or edit customer
14. Record debt
15. Record repayment
16. Reports
17. Global search
18. More
19. Settings
20. Backup and restore
21. App lock

## 8. Key User Flows

### Record a paid sale

```mermaid
flowchart TD
    A["Tap New Sale"] --> B["Select products"]
    B --> C["Adjust quantity"]
    C --> D["Review total"]
    D --> E["Choose Paid"]
    E --> F["Save sale"]
    F --> G["Update stock and dashboard"]
```

### Record a credit sale

```mermaid
flowchart TD
    A["Create sale"] --> B["Choose Unpaid or Partial"]
    B --> C["Select customer"]
    C --> D["Enter amount paid"]
    D --> E["Save sale"]
    E --> F["Create debt transaction"]
```

### Record a repayment

```mermaid
flowchart TD
    A["Open customer"] --> B["Tap Record Payment"]
    B --> C["Enter amount"]
    C --> D["Confirm payment"]
    D --> E["Update debt balance"]
```

## 9. Business Rules

### Currency

- Every transaction stores its original currency and amount.
- The exchange rate used at the time of a transaction must also be stored.
- Changing the current exchange rate must not change old transaction totals.
- Reports can show a combined total using the stored transaction exchange rates.
- Money must use decimal-safe storage; do not use floating-point values for calculations.

### Sales

- A saved sale has a permanent sale number.
- A sale total cannot be negative.
- Paid amount cannot exceed the sale total.
- An unpaid or partially paid sale requires a customer.
- Editing a sale must correctly reverse and reapply stock changes.
- Cancelling a sale preserves the record and reverses its stock effect.

### Inventory

- Stock changes must be recorded as movements.
- Product stock should not be replaced silently.
- The app may allow negative stock only if the user enables it in settings.
- Archived products remain visible in past transactions.

### Debt

- Debt balance is calculated from debt and repayment transactions.
- Repayments cannot be negative.
- A repayment larger than the current debt requires confirmation and a clear explanation.
- Deleting a related sale must correctly update the customer's debt.

### Deletion

- Use soft deletion or cancellation for important financial records.
- Confirm destructive actions.
- Show an undo option when a safe undo is possible.

## 10. Local Data Model

The exact schema may change during implementation, but the app needs these main entities:

| Entity          | Important fields                                                                                                                  |
| --------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| BusinessProfile | id, name, phone, address, language, defaultCurrency, exchangeRate                                                                 |
| Product         | id, name, sku, categoryId, costPrice, salePrice, stock, unit, lowStockLevel, imagePath, isArchived                                |
| Category        | id, name, type, color                                                                                                             |
| Customer        | id, name, phone, note, isArchived                                                                                                 |
| Sale            | id, saleNumber, customerId, subtotal, discount, total, paidAmount, currency, exchangeRate, paymentStatus, note, createdAt, status |
| SaleItem        | id, saleId, productId, productNameSnapshot, quantity, unitPrice, costPriceSnapshot, total                                         |
| Expense         | id, categoryId, amount, currency, exchangeRate, note, createdAt                                                                   |
| DebtTransaction | id, customerId, saleId, type, amount, currency, exchangeRate, note, createdAt                                                     |
| StockMovement   | id, productId, saleId, type, quantity, reason, createdAt                                                                          |
| AppSetting      | key, value                                                                                                                        |

Important product and price values should be copied into each sale item. This preserves old records when a product name or price changes later.

## 11. Offline-First Requirements

- All core features work without internet access.
- The app starts and loads records from the local database.
- No sign-in is required.
- No analytics or advertising SDK is required for the MVP.
- Images are stored in the app's private local directory.
- Backup is initiated manually by the user.
- A backup contains database records, settings, and product images.
- Backup files should use a versioned format for future compatibility.
- Restore validates the backup before replacing current data.
- The app creates a safety backup before a restore when possible.
- The user receives a clear warning that uninstalling the app may remove local data.

## 12. Backup and Export

### Full backup

- Export one portable PhsarNote backup file
- Include a schema version and backup date
- Include product images
- Protect sensitive backups with optional encryption
- Validate file integrity during restore

### CSV export

Allow separate exports for:

- Sales
- Sale items
- Expenses
- Products
- Customers
- Debt transactions

CSV export is for viewing and analysis. Full app restoration should use the PhsarNote backup format instead.

## 13. Design Direction

PhsarNote should look human-designed, calm, and practical.

### Visual principles

- Minimal and content-focused
- Neutral background with one strong accent color
- Clear spacing instead of many borders
- Small number of card styles
- No gradients in the main interface
- No emoji as interface icons
- No decorative illustrations on every empty state
- No long marketing text inside the app
- Use familiar icons and direct labels
- Use charts only when they improve understanding

### Light theme

| Token          | Color     | Usage                                                 |
| -------------- | --------- | ----------------------------------------------------- |
| Primary        | `#245C4F` | Main actions, selected state, positive brand identity |
| Primary soft   | `#E5EFEB` | Selected backgrounds and subtle highlights            |
| Background     | `#F7F8F6` | Main app background                                   |
| Surface        | `#FFFFFF` | Cards, sheets, and dialogs                            |
| Text primary   | `#18201D` | Main content                                          |
| Text secondary | `#68716D` | Supporting content                                    |
| Border         | `#E2E6E3` | Dividers and input outlines                           |
| Success        | `#2E7D5B` | Paid and positive states                              |
| Warning        | `#C78322` | Low stock and partial payment                         |
| Danger         | `#C64B4B` | Unpaid, deletion, and errors                          |

### Dark theme

| Token          | Color     |
| -------------- | --------- |
| Primary        | `#79B6A4` |
| Background     | `#111513` |
| Surface        | `#1A201D` |
| Text primary   | `#F1F4F2` |
| Text secondary | `#A8B1AD` |
| Border         | `#303834` |

### Typography

- Khmer: **Noto Sans Khmer**
- English and numbers: **Inter**
- Use tabular figures for money and report totals when available.
- Prefer 14–16 px body text.
- Use medium or semibold weight for titles.
- Avoid oversized headings and excessive bold text.

### Shape and spacing

- Base spacing unit: 4 px
- Common spacing: 8, 12, 16, 20, and 24 px
- Card radius: 12 px
- Input radius: 10 px
- Button radius: 10 px
- Minimum touch target: 44 × 44 px
- Use subtle shadows only for floating elements

### Icons

Use one consistent outlined icon set, such as Material Symbols Rounded. Use filled variants only for selected navigation items.

## 14. Flutter Technical Plan

### Recommended stack

| Area                    | Choice                                                             |
| ----------------------- | ------------------------------------------------------------------ |
| Framework               | Flutter                                                            |
| Architecture            | Feature-first with separated data, domain, and presentation layers |
| State management        | GetX                                                               |
| Local database          | Drift with SQLite                                                  |
| Navigation              | GetX routes                                                        |
| Localization            | Flutter localization with ARB files                                |
| Immutable models        | Freezed                                                            |
| Data serialization      | json_serializable                                                  |
| Charts                  | fl_chart                                                           |
| Local notifications     | flutter_local_notifications                                        |
| Biometrics              | local_auth                                                         |
| File access and sharing | file_picker, path_provider, and share_plus                         |
| PDF or image receipt    | Add after the MVP is stable                                        |

Package versions should be selected and verified when development begins.

### Suggested project structure

```text
lib/
├── app/
│   ├── bindings/
│   ├── routes/
│   ├── theme/
│   └── localization/
├── core/
│   ├── database/
│   ├── errors/
│   ├── extensions/
│   ├── services/
│   ├── utils/
│   └── widgets/
├── features/
│   ├── onboarding/
│   ├── dashboard/
│   ├── sales/
│   ├── products/
│   ├── inventory/
│   ├── expenses/
│   ├── customers/
│   ├── debts/
│   ├── reports/
│   ├── search/
│   ├── backup/
│   └── settings/
└── main.dart
```

Each feature can contain:

```text
feature_name/
├── data/
│   ├── models/
│   ├── repositories/
│   └── sources/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── use_cases/
└── presentation/
    ├── bindings/
    ├── controllers/
    ├── pages/
    └── widgets/
```

For a small MVP, do not create empty layers or one-file abstractions. Add separation only when a feature needs it.

## 15. Privacy and Security

- Store data in the app's private local directory.
- Do not collect business or customer data.
- Do not request unnecessary permissions.
- Hide sensitive content in the app switcher when app lock is enabled.
- Support a PIN and device biometrics.
- Encrypt backup files when the user sets a backup password.
- Never claim that local data is recoverable unless the user created a backup.

## 16. Accessibility and Localization

- Support Khmer and English from the first MVP.
- Design layouts for longer Khmer labels.
- Avoid fixed text widths and fixed screen heights.
- Support system text scaling.
- Maintain accessible color contrast.
- Do not communicate payment or stock status using color alone.
- Add text labels or icons to status colors.
- Format dates, currency, and numbers according to the selected language.
- Test on small Android phones and common iPhone sizes.

## 17. MVP Development Phases

### Phase 1: Foundation

- Create Flutter project structure
- Add themes and localization
- Create local database
- Implement onboarding and settings
- Add reusable form, amount, status, and empty-state components

### Phase 2: Products and sales

- Product and category management
- Stock movements
- New sale workflow
- Sale history and details
- Paid, partial, and unpaid payment states

### Phase 3: Expenses and debt

- Expense categories and records
- Customer management
- Debt and repayment history
- Dashboard summaries

### Phase 4: Reports and data safety

- Date filters and basic reports
- Search
- Full backup and restore
- CSV export
- App lock

### Phase 5: Quality and release

- Khmer language review
- Accessibility testing
- Database migration tests
- Backup and restore tests
- Performance testing with large local datasets
- App icons, screenshots, privacy policy, and store preparation

## 18. MVP Acceptance Criteria

The MVP is ready when:

- A new user can finish onboarding without an account or internet.
- A user can add products and record a paid sale.
- Stock decreases correctly after a sale.
- A user can record expenses.
- A user can create a customer and record an unpaid or partial sale.
- Repayments correctly reduce customer debt.
- Dashboard and report totals match stored transactions.
- KHR and USD calculations remain correct after the exchange rate changes.
- All core workflows work in airplane mode.
- Khmer and English layouts are readable.
- A full backup can restore records and product images successfully.
- Existing data survives app upgrades through tested database migrations.
- Destructive actions require confirmation or offer undo.

## 19. Testing Checklist

### Functional

- Create, edit, archive, and search products
- Record paid, partial, and unpaid sales
- Cancel and edit a sale
- Verify stock after sale changes
- Add expenses in both currencies
- Add debt and multiple repayments
- Change the exchange rate and verify old records
- Filter reports by date
- Export and restore a backup

### Edge cases

- Zero stock
- Negative stock disabled
- Very large amounts
- Decimal quantities
- Empty product or customer list
- Deleted or archived related records
- Duplicate save caused by rapid tapping
- Interrupted backup or restore
- Corrupted backup file
- Low device storage
- Khmer text with long names

### Performance

Test with at least:

- 2,000 products
- 10,000 sales
- 30,000 sale items
- 5,000 expenses
- 1,000 customers

The home screen and common lists should remain responsive.

## 20. Future Features

Consider these only after users validate the offline MVP:

- Optional encrypted cloud backup
- Multiple businesses
- Supplier management
- Purchase orders
- Barcode scanning
- Receipt printing
- Bluetooth thermal printer support
- Shared staff access
- Advanced reports
- Customer payment reminders
- Data import from spreadsheets

## 21. Product Principle

> If a feature makes PhsarNote feel more complicated than a paper notebook, it must provide a clear and frequent benefit to remain in the app.
