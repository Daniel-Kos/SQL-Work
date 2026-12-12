# PR21 Report: Field Constraints, Numbers, and Dates

## Table `payments`: Constraints Summary
- **id**: `PRIMARY KEY` (auto-increment).
- **rental_id**: `NOT NULL` + `FOREIGN KEY` (references `rentals`).
- **amount**: `NOT NULL` + `CHECK (amount > 0)` (only positive values).
- **method**: `NOT NULL` + `CHECK (method IN ('наличные', 'карта', 'перевод'))` (only allowed strings).
- **receipt**: `UNIQUE` (no duplicate receipts, but allows multiple NULLs).
- **paid_at**: `NOT NULL` + `DEFAULT (date('now'))` (automatically fills current date).

## Violation Attempts (Real SQLite Errors)
1. Missing `amount` (NOT NULL): `NOT NULL constraint failed: payments.amount`
2. Explicit `NULL` amount: `NOT NULL constraint failed: payments.amount`
3. Negative amount (CHECK > 0): `CHECK constraint failed: amount > 0`
4. Invalid method (CHECK list): `CHECK constraint failed: method IN ('наличные', 'карта', 'перевод')`
5. Duplicate receipt (UNIQUE): `UNIQUE constraint failed: payments.receipt`
6. Invalid UPDATE (CHECK): `CHECK constraint failed: method IN ('наличные', 'карта', 'перевод')`

## Number Formatting
- **Integer division:** `10 / 3` returns `3` (both operands are integers).
- **Float division:** `10.0 / 3` returns `3.3333333333333335`.
- **Rounding:** `ROUND(AVG(amount), 2)` returns `333.33`.
- **Casting:** `CAST(400.9 AS INTEGER)` returns `400` (truncates the fractional part, does not round).
- **Money format:** `printf('%.2f', amount)` returns `500.00` (as a string).

## Date Formatting and Trap
- **Human format:** `strftime('%d.%m.%Y', rent_date)` returns `02.11.2026`. The underlying data remains `2026-11-02`.
- **Date arithmetic:** `julianday(return_date) - julianday(rent_date)` returns the difference in days.
- **The Trap:** Comparing an ISO date with a Russian formatted string (`rent_date >= '05.11.2026'`) selects all rows because string comparison is character-by-character, and `'2026…'` starts with `'2'` (which is greater than `'0'`). Always compare dates in `YYYY-MM-DD` format.

## Custom Table `reviews` (Part 6)
Created table `reviews` with fields: `id`, `client_id` (NOT NULL), `rating` (CHECK 1-5), `comment` (DEFAULT 'Нет комментария'), `review_date` (DEFAULT date('now')).
All constraints work on insert and update.