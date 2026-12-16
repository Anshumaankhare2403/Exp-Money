# ExpMoney User Guide

ExpMoney is designed for fast, private, offline monthly budgeting on Android with zero internet access or account setup.

---

## 1. Navigating the App

The bottom navigation bar has three tabs:

1. **Overview:** Monthly spend summary, category progress cards, threshold alerts, and chronological expenses list.
2. **Budgets:** Monthly spending cap configuration (`Fixed`, `Fun`, `Unexpected`) and alert percentage sliders.
3. **Backup:** Appearance theme selector (`System`, `Light`, `Dark`) plus local `.db`, `.csv`, and `.xlsx` export/restore tools.

---

## 2. Managing Monthly Expenses

### Selecting a Month
- At the top of the **Overview** screen, use `<` and `>` on the month pill (e.g., `December 2026`) to inspect past or upcoming months.

### Logging, Editing, and Deleting Expenses
1. Tap **Log Expense** on the Overview screen.
2. Choose one of the three primary categories:
   - **Fixed:** Rent, utilities, internet, recurring bills.
   - **Fun:** Dining, cinema, entertainment, hobbies.
   - **Unexpected:** Repairs, medical, emergency costs.
3. Enter the **Amount**, **Title**, **Expense Date**, and optional **Note**.
4. Tap **Save Expense** — totals, remaining balance, and alerts update immediately.
5. Tap any expense card to edit it, or tap the trash icon on the right to delete it.

---

## 3. Budget Caps & Threshold Alerts

1. Switch to the **Budgets** tab.
2. Tap **Copy Prev** to copy the previous month's caps into the selected month (only fills missing categories).
3. Tap any category card (`Fixed`, `Fun`, `Unexpected`) to set:
   - **Monthly Cap:** Leave empty or `0.00` to disable the cap.
   - **Warning Alert Threshold:** Adjustable from `50%` to `100%` (defaults to `80%`).
4. **Alert States on Overview:**
   - **No cap:** Cap is `0`.
   - **On track:** Spending is below the configured warning percentage.
   - **Near cap:** Spending reaches or exceeds the warning percentage (triggers the amber alert banner).
   - **Cap reached / Over cap:** Spending hits `100%` or exceeds the cap (triggers the red alert banner and negative remaining amount).

---

## 4. Light, Pure-Black Dark & System Themes

- **Quick Toggle:** Tap the **Dark / Light** pill button in the top-right corner of the **Overview** screen for instant switching.
- **System / Light / Dark Mode:** Open the **Backup** tab and use the **Appearance** segmented control to choose `System` (follows Android OS setting), `Light` (`#F3F7F6` + `#8BBBC9`), or `Dark` (**true `#000000` black** background with dark elevated cards).
- Your theme selection is saved locally in SQLite and persists across app restarts.

---

## 5. Exporting & Restoring Local Files

Open the **Backup** tab to export or restore via Android's native Storage Access Framework (SAF) picker:

- **Export `.db` / Restore `.db`:** Full binary SQLite snapshot of all months, budgets, expenses, and settings. Restoring requires confirmation and replaces the current database only after validating the file.
- **Export `.csv` / Import `.csv`:** Portable spreadsheet text format for expenses.
- **Export `.xlsx`:** Multi-sheet Microsoft Excel workbook containing both `Expenses` and `Monthly Summary` sheets.
