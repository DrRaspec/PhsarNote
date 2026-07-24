# PhsarNote Project Structure

This document is the implementation guide for the PhsarNote Flutter app. Use it
when adding files, features, dependencies, or tests. Product requirements and
business rules remain in [README.md](README.md).

## 1. Project Status

The repository currently contains the Flutter platform projects, the app theme,
and the first asset set. Most application features and the local database are
not implemented yet.

```text
phsar_note/
├── android/                  # Android host project
├── assets/
│   ├── animations/lotties/  # Lottie animation files
│   ├── icons/               # SVG icons grouped by purpose
│   ├── illustrations/       # Empty-state and supporting artwork
│   └── images/common/       # Shared raster images
├── ios/                      # iOS host project
├── lib/
│   ├── app/
│   │   └── theme/           # Color, spacing, typography, and ThemeData
│   └── main.dart            # Application entry point
├── analysis_options.yaml    # Dart analyzer and lint configuration
├── pubspec.yaml             # Packages, assets, and app metadata
└── README.md                # Product scope, rules, and roadmap
```

Do not create all folders in the proposed structure immediately. Add a folder
when its first real implementation file is added.

## 2. Complete Target Structure

Use a feature-first architecture. Code that belongs to one business feature
stays together; code used by several features belongs in `core`; application
configuration belongs in `app`.

The following is the complete proposed structure, not a list of folders that
must all be created immediately. File names are examples and may be adjusted as
the implementation becomes clearer.

```text
phsar_note/
├── android/                              # Android host project
├── ios/                                  # iOS host project
├── assets/
│   ├── animations/
│   │   └── lotties/
│   ├── fonts/
│   │   ├── Noto_Sans/
│   │   └── Noto_Sans_Khmer/
│   ├── icons/
│   │   ├── actions/
│   │   ├── brand/
│   │   ├── common/
│   │   ├── data/
│   │   ├── navigation/
│   │   ├── products/
│   │   └── settings/
│   ├── illustrations/
│   └── images/
│       └── common/
├── lib/
│   ├── app/
│   │   ├── bindings/
│   │   │   └── initial_binding.dart
│   │   ├── localization/
│   │   │   ├── arb/
│   │   │   │   ├── app_en.arb
│   │   │   │   └── app_km.arb
│   │   │   └── locale_controller.dart
│   │   ├── routes/
│   │   │   ├── app_pages.dart
│   │   │   └── app_routes.dart
│   │   ├── shell/
│   │   │   ├── main_shell_binding.dart
│   │   │   ├── main_shell_controller.dart
│   │   │   ├── main_shell_page.dart
│   │   │   └── main_navigation_bar.dart
│   │   └── theme/
│   │       ├── app_colors.dart
│   │       ├── app_sizes.dart
│   │       ├── app_theme.dart
│   │       └── app_typography.dart
│   ├── core/
│   │   ├── database/
│   │   │   ├── daos/
│   │   │   │   ├── customers_dao.dart
│   │   │   │   ├── debts_dao.dart
│   │   │   │   ├── expenses_dao.dart
│   │   │   │   ├── products_dao.dart
│   │   │   │   ├── sales_dao.dart
│   │   │   │   └── stock_movements_dao.dart
│   │   │   ├── migrations/
│   │   │   │   └── migration_strategy.dart
│   │   │   ├── tables/
│   │   │   │   ├── app_settings_table.dart
│   │   │   │   ├── business_profiles_table.dart
│   │   │   │   ├── categories_table.dart
│   │   │   │   ├── customers_table.dart
│   │   │   │   ├── debt_transactions_table.dart
│   │   │   │   ├── expenses_table.dart
│   │   │   │   ├── products_table.dart
│   │   │   │   ├── sale_items_table.dart
│   │   │   │   ├── sales_table.dart
│   │   │   │   └── stock_movements_table.dart
│   │   │   ├── app_database.dart
│   │   │   └── database_constants.dart
│   │   ├── enums/
│   │   │   ├── currency.dart
│   │   │   ├── payment_status.dart
│   │   │   └── transaction_status.dart
│   │   ├── errors/
│   │   │   ├── app_exception.dart
│   │   │   └── failure.dart
│   │   ├── extensions/
│   │   │   ├── context_extensions.dart
│   │   │   └── date_time_extensions.dart
│   │   ├── services/
│   │   │   ├── app_lock_service.dart
│   │   │   ├── file_storage_service.dart
│   │   │   ├── notification_service.dart
│   │   │   └── preferences_service.dart
│   │   ├── utils/
│   │   │   ├── currency_formatter.dart
│   │   │   ├── date_formatter.dart
│   │   │   ├── id_generator.dart
│   │   │   ├── money.dart
│   │   │   └── validators.dart
│   │   └── widgets/
│   │       ├── app_empty_state.dart
│   │       ├── app_error_view.dart
│   │       ├── app_loading_view.dart
│   │       ├── app_scaffold.dart
│   │       ├── amount_field.dart
│   │       └── confirmation_dialog.dart
│   ├── features/
│   │   ├── onboarding/
│   │   │   ├── domain/
│   │   │   │   └── use_cases/complete_onboarding.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/onboarding_binding.dart
│   │   │       ├── controllers/onboarding_controller.dart
│   │   │       ├── pages/onboarding_page.dart
│   │   │       └── widgets/
│   │   ├── dashboard/
│   │   │   ├── data/
│   │   │   │   └── repositories/dashboard_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/dashboard_summary.dart
│   │   │   │   └── repositories/dashboard_repository.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/dashboard_binding.dart
│   │   │       ├── controllers/dashboard_controller.dart
│   │   │       ├── pages/dashboard_page.dart
│   │   │       └── widgets/
│   │   ├── products/
│   │   │   ├── data/
│   │   │   │   ├── models/product_model.dart
│   │   │   │   ├── repositories/product_repository_impl.dart
│   │   │   │   └── sources/product_local_source.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/product.dart
│   │   │   │   ├── repositories/product_repository.dart
│   │   │   │   └── use_cases/
│   │   │   │       ├── archive_product.dart
│   │   │   │       └── save_product.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/product_binding.dart
│   │   │       ├── controllers/
│   │   │       │   ├── product_form_controller.dart
│   │   │       │   └── products_controller.dart
│   │   │       ├── pages/
│   │   │       │   ├── product_detail_page.dart
│   │   │       │   ├── product_form_page.dart
│   │   │       │   └── products_page.dart
│   │   │       └── widgets/
│   │   ├── inventory/
│   │   │   ├── data/
│   │   │   │   └── repositories/inventory_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/stock_movement.dart
│   │   │   │   ├── repositories/inventory_repository.dart
│   │   │   │   └── use_cases/adjust_stock.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/inventory_binding.dart
│   │   │       ├── controllers/stock_adjustment_controller.dart
│   │   │       └── pages/stock_adjustment_page.dart
│   │   ├── sales/
│   │   │   ├── data/
│   │   │   │   ├── models/
│   │   │   │   │   ├── sale_item_model.dart
│   │   │   │   │   └── sale_model.dart
│   │   │   │   ├── repositories/sale_repository_impl.dart
│   │   │   │   └── sources/sale_local_source.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── sale.dart
│   │   │   │   │   └── sale_item.dart
│   │   │   │   ├── repositories/sale_repository.dart
│   │   │   │   └── use_cases/
│   │   │   │       ├── cancel_sale.dart
│   │   │   │       ├── create_sale.dart
│   │   │   │       └── update_sale.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/sale_binding.dart
│   │   │       ├── controllers/
│   │   │       │   ├── sale_form_controller.dart
│   │   │       │   └── sales_controller.dart
│   │   │       ├── pages/
│   │   │       │   ├── sale_detail_page.dart
│   │   │       │   ├── sale_form_page.dart
│   │   │       │   └── sales_page.dart
│   │   │       └── widgets/
│   │   ├── expenses/
│   │   │   ├── data/
│   │   │   │   ├── models/expense_model.dart
│   │   │   │   └── repositories/expense_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/expense.dart
│   │   │   │   └── repositories/expense_repository.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/expense_binding.dart
│   │   │       ├── controllers/
│   │   │       │   ├── expense_form_controller.dart
│   │   │       │   └── expenses_controller.dart
│   │   │       ├── pages/
│   │   │       │   ├── expense_form_page.dart
│   │   │       │   └── expenses_page.dart
│   │   │       └── widgets/
│   │   ├── customers/
│   │   │   ├── data/
│   │   │   │   ├── models/customer_model.dart
│   │   │   │   └── repositories/customer_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/customer.dart
│   │   │   │   └── repositories/customer_repository.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/customer_binding.dart
│   │   │       ├── controllers/
│   │   │       │   ├── customer_form_controller.dart
│   │   │       │   └── customers_controller.dart
│   │   │       ├── pages/
│   │   │       │   ├── customer_detail_page.dart
│   │   │       │   ├── customer_form_page.dart
│   │   │       │   └── customers_page.dart
│   │   │       └── widgets/
│   │   ├── debts/
│   │   │   ├── data/
│   │   │   │   ├── models/debt_transaction_model.dart
│   │   │   │   └── repositories/debt_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/debt_transaction.dart
│   │   │   │   ├── repositories/debt_repository.dart
│   │   │   │   └── use_cases/
│   │   │   │       ├── record_debt.dart
│   │   │   │       └── record_repayment.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/debt_binding.dart
│   │   │       ├── controllers/
│   │   │       │   ├── debt_controller.dart
│   │   │       │   └── repayment_controller.dart
│   │   │       ├── pages/
│   │   │       │   ├── record_debt_page.dart
│   │   │       │   └── record_repayment_page.dart
│   │   │       └── widgets/
│   │   ├── reports/
│   │   │   ├── data/repositories/report_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/report_summary.dart
│   │   │   │   └── repositories/report_repository.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/report_binding.dart
│   │   │       ├── controllers/report_controller.dart
│   │   │       ├── pages/reports_page.dart
│   │   │       └── widgets/
│   │   ├── search/
│   │   │   ├── domain/entities/search_result.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/search_binding.dart
│   │   │       ├── controllers/search_controller.dart
│   │   │       ├── pages/search_page.dart
│   │   │       └── widgets/
│   │   ├── backup/
│   │   │   ├── data/repositories/backup_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── repositories/backup_repository.dart
│   │   │   │   └── use_cases/
│   │   │   │       ├── create_backup.dart
│   │   │   │       └── restore_backup.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/backup_binding.dart
│   │   │       ├── controllers/backup_controller.dart
│   │   │       └── pages/backup_page.dart
│   │   └── settings/
│   │       ├── data/repositories/settings_repository_impl.dart
│   │       ├── domain/
│   │       │   ├── entities/app_settings.dart
│   │       │   └── repositories/settings_repository.dart
│   │       └── presentation/
│   │           ├── bindings/settings_binding.dart
│   │           ├── controllers/settings_controller.dart
│   │           ├── pages/
│   │           │   ├── app_lock_page.dart
│   │           │   └── settings_page.dart
│   │           └── widgets/
│   ├── gen/                             # Generated assets/localization
│   └── main.dart                        # Application entry point
├── test/
│   ├── app/
│   ├── core/
│   │   ├── database/
│   │   │   └── migrations/
│   │   └── utils/
│   ├── features/
│   │   ├── onboarding/
│   │   ├── dashboard/
│   │   ├── products/
│   │   ├── inventory/
│   │   ├── sales/
│   │   ├── expenses/
│   │   ├── customers/
│   │   ├── debts/
│   │   ├── reports/
│   │   ├── search/
│   │   ├── backup/
│   │   └── settings/
│   └── helpers/
│       ├── database_test_helper.dart
│       ├── fixture_reader.dart
│       └── widget_test_helper.dart
├── integration_test/
│   ├── backup_restore_flow_test.dart
│   ├── credit_sale_flow_test.dart
│   └── paid_sale_flow_test.dart
├── analysis_options.yaml
├── l10n.yaml
├── pubspec.yaml
├── pubspec.lock
├── PROJECT_STRUCTURE.md
└── README.md
```

### Dependency direction

```text
presentation ──────→ domain ←────── data
     │                                │
     └────────────→ core ←────────────┘
```

- `presentation` may depend on its feature's `domain` code and shared `core`
  code.
- `data` implements contracts declared in `domain`.
- `domain` contains business concepts and rules. It must not import Flutter,
  GetX, database, UI, or feature data code.
- One feature must not import another feature's `presentation` or `data`
  folders.
- Share behavior through a domain contract or a focused service, not by reaching
  into another controller.

## 3. Feature Layout

Start a small feature with only the folders it needs:

```text
features/products/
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

Folder responsibilities:

| Folder                     | Responsibility                                       |
| -------------------------- | ---------------------------------------------------- |
| `data/models`              | Database/DTO models and mapping to domain entities   |
| `data/sources`             | Direct database, file, or platform access            |
| `data/repositories`        | Implementations of domain repository contracts       |
| `domain/entities`          | Business objects without framework dependencies      |
| `domain/repositories`      | Abstract contracts required by use cases             |
| `domain/use_cases`         | A named business operation when logic is non-trivial |
| `presentation/controllers` | GetX state and user-action coordination              |
| `presentation/pages`       | Route-level screens                                  |
| `presentation/widgets`     | Widgets used only by this feature                    |
| `presentation/bindings`    | Lazy registration of feature dependencies            |

Keep simple operations simple. A controller may call a repository directly
until a use case contains meaningful business logic or is reused.

## 4. File and Code Conventions

- Use `snake_case.dart` for files and folders.
- Use `UpperCamelCase` for types and `lowerCamelCase` for members.
- Name screens `*_page.dart`, controllers `*_controller.dart`, bindings
  `*_binding.dart`, and repository contracts `*_repository.dart`.
- Suffix repository implementations with `_repository_impl.dart`.
- Prefer one public primary type per file.
- Use package imports for files across top-level areas:
  `package:phsar_note/core/...`.
- Use relative imports only within a small, closely related folder.
- Keep widgets focused; extract a widget when it is reused or makes a page
  materially easier to understand.
- Do not put business calculations in widgets.
- Do not access Drift tables directly from pages or controllers.
- Do not edit generated files in `lib/gen/` or files ending in `.g.dart` or
  `.freezed.dart`.

## 5. State, Navigation, and Dependency Injection

PhsarNote currently uses GetX.

- Define route strings in `app/routes/app_routes.dart`.
- Define `GetPage` entries in `app/routes/app_pages.dart`.
- Give each feature route a binding that lazily registers its controller and
  dependencies.
- Use an app binding only for long-lived shared services such as the database,
  settings, localization, and app lock.
- Keep observable state inside controllers; pages render state and forward user
  actions.
- Dispose feature-scoped dependencies when their route is removed.
- Pass stable identifiers through routes, then load the current record from the
  repository. Do not pass a mutable database model between screens.

## 6. Data and Business Rules

The app is offline-first. SQLite is the source of truth; UI state is not a
permanent data store.

- Perform a sale, its stock movements, and any debt creation in one database
  transaction.
- Store money as an integer in the currency's smallest supported unit or use an
  explicitly decimal-safe representation. Never calculate money with `double`.
- Store each transaction's original currency and the exchange rate used at that
  time.
- Store product name, unit price, and cost snapshots on sale items.
- Calculate stock from auditable stock movements; never change important stock
  silently.
- Calculate debt from debt and repayment transactions; never directly edit a
  customer's balance.
- Cancel or soft-delete important financial records so history remains
  traceable.
- Add and test a migration whenever the persisted schema changes.

See the complete rules in the `Business Rules` and `Local Data Model` sections
of [README.md](README.md).

## 7. Theme, Localization, and Assets

### Theme

- Use `AppColors`, `AppSpacing`, `AppRadius`, `AppIconSize`, and
  `AppTypography`; do not scatter literal design values through feature code.
- Prefer values from `Theme.of(context)` when a semantic Material theme value
  exists.
- Add dark-theme values centrally rather than branching on brightness inside
  individual widgets.

### Localization

- All user-visible text must be localizable in Khmer and English.
- Do not place translated text in controllers, repositories, or database rows
  unless it is user-created content.
- Test long Khmer labels, text scaling, small screens, and empty/error states.
- Format currency, numbers, and dates according to the selected app locale.

### Assets

- Put assets in the closest existing category under `assets/`.
- Use lowercase `snake_case` file names.
- Register a new asset directory in `pubspec.yaml`.
- Run asset generation after changing registered assets.
- Reference generated asset constants where available instead of raw path
  strings.
- Do not add duplicate icons with different names.

## 8. Tests

Mirror production structure under `test/`:

```text
test/
├── core/
├── features/
│   └── products/
│       ├── data/
│       ├── domain/
│       └── presentation/
└── helpers/
```

Use:

- Unit tests for money, exchange-rate, stock, debt, validation, and repository
  logic.
- Database tests for constraints, transactions, queries, and every migration.
- Controller tests for loading, success, empty, validation, and failure states.
- Widget tests for critical forms and workflows in both Khmer and English.
- Integration tests for paid sales, credit sales, repayment, backup, and restore.

Every bug fix should include a regression test when practical.

## 9. Development Commands

Run commands from the repository root:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format .
flutter analyze
flutter test
flutter run
```

Use continuous code generation while editing generated models or database code:

```bash
dart run build_runner watch --delete-conflicting-outputs
```

Before opening a pull request, at minimum run:

```bash
dart format .
flutter analyze
flutter test
```

## 10. Adding a Feature

1. Confirm the feature and business rules in `README.md`.
2. Identify the smallest vertical slice that provides user value.
3. Add or update domain entities and repository contracts.
4. Add the database schema, migration, query, and repository implementation.
5. Add a controller and feature binding.
6. Add the route, page, and feature-local widgets.
7. Add Khmer and English strings and any required assets.
8. Test business rules first, then controller and widget behavior.
9. Run code generation, formatting, analysis, and tests.
10. Update this document only if the architectural convention changes.

Example: the first products slice should support creating a product and listing
saved products before adding archive, image, filtering, or advanced stock flows.

## 11. Recommended Build Order

Follow the phases in `README.md`, with this technical sequence:

1. App routes, bindings, localization, and startup configuration.
2. Drift database foundation, schema versioning, and migration tests.
3. Settings and onboarding.
4. Products, categories, and stock movements.
5. Sales and payment states.
6. Expenses.
7. Customers, debts, and repayments.
8. Dashboard, reports, and global search.
9. Backup, restore, CSV export, and app lock.

Avoid implementing reports before the underlying transaction models and queries
are stable.

## 12. Definition of Done

A change is complete when:

- It follows the dependency rules in this guide.
- Business data remains correct across failure and cancellation paths.
- User-visible text works in Khmer and English.
- Loading, empty, error, and success states are handled.
- Touch targets, text scaling, and small-screen layouts remain usable.
- Relevant tests pass and generated files are current.
- `dart format .`, `flutter analyze`, and `flutter test` pass.
- New assets and dependencies are declared in `pubspec.yaml`.
- Schema changes include a migration and migration test.
