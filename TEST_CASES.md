# PeraWise Test Cases

| ID | Test | Steps | Expected Result | Status |
|---|---|---|---|---|
| TC-01 | Home screen display | Launch the application | PeraWise title, remaining-balance card, and add button appear | Pass |
| TC-02 | Open add-expense screen | Tap the floating add button | Add Expense screen and amount field appear | Pass |
| TC-03 | Missing amount validation | Open Add Expense and tap Save without an amount | "Please enter an amount" appears | Pass |
| TC-04 | Invalid amount | Enter zero or a negative amount | Amount must be greater than zero | Ready for manual test |
| TC-05 | Add expense | Enter amount, category, date, and optional note, then Save | Expense appears in the list and monthly total updates | Ready for manual test |
| TC-06 | Edit expense | Tap an expense and change its information | Updated expense is saved and displayed | Ready for manual test |
| TC-07 | Delete expense | Swipe an expense and confirm deletion | Expense is removed from SQLite and the list | Ready for manual test |
| TC-08 | Filter category | Select a category chip | Only matching expenses are listed | Ready for manual test |
| TC-09 | Set budget | Enter a positive budget and save | Budget is displayed and remaining balance updates | Ready for manual test |
| TC-10 | Near-budget warning | Set a budget and add expenses totaling at least 80 percent | Warning is displayed | Ready for manual test |
| TC-11 | Budget persistence | Set a budget, close the app, and reopen it | Saved budget is restored | Ready for manual test |
| TC-12 | Category summary | Add expenses in the current month | Summary screen displays totals by category | Ready for manual test |
