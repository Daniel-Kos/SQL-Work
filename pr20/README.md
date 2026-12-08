# PR20 Report: Creating a Form and Managing Its Appearance

## Comparison: Raw SELECT vs. Form (View)

**Raw SELECT (3 tables):** 
The raw query returns 6 columns (`id`, `client_id`, `tool_id`, `name`, `name`, `deposit`). The headers are technical (`client_id`, `tool_id`), and the column `name` is duplicated because both the `clients` and `tools` tables have a column with the same name.

**Form (View `v_rent_card`):** 
The form returns 4 columns (`Клиент`, `Инструмент`, `Выдано`, `Залог`). The headers are human-readable, there are no duplicate names, and irrelevant data (like internal IDs) is hidden.

## How SQLite Formats Numbers, Dates, and Strings

*   **Rounding:** Used `ROUND(value, 1)` to leave one decimal digit, and `CAST(ROUND(value) AS INTEGER)` to produce a true integer without a decimal tail.
*   **Date formatting:** Dates are stored as ISO strings (e.g., `2026-11-02`). I used the `substr()` function to extract parts of the string and build the "Russian" format `02.11.2026`.
*   **String concatenation:** SQLite uses the `||` operator. However, if any part of the string is `NULL`, the whole result becomes `NULL`. To handle this, I used the `CASE` operator to replace `NULL` with the text 'на руках'.

## Real Output of One Form (v_rent_card)

```text
Клиент         Инструмент     Статус             Залог  Выдано
Абрамов Пётр   Дрель ударная  вернул 2026-11-05  500.0  2026-11-02
Ковалёва Мария Шуруповёрт     на руках           400.0  2026-11-03
Смирнов Игорь  Молоток        вернул 2026-11-06  100.0  2026-11-04
Абрамов Пётр   Перфоратор     на руках           800.0  2026-11-06
Ковалёва Мария Пила           вернул 2026-11-09  150.0  2026-11-07
```
