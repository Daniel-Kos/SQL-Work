-- ============================================================
-- PR20. Creating a Form. Managing Form Appearance. (SQLite)
-- ============================================================

-- Raw SELECT (3 tables joined)
SELECT r.id, r.client_id, r.tool_id, c.name, t.name, r.deposit
FROM rentals r
JOIN clients c ON r.client_id = c.id
JOIN tools t ON r.tool_id = t.id;

-- Raw SELECT with *
SELECT * FROM rentals r
JOIN clients c ON r.client_id = c.id
JOIN tools t ON r.tool_id = t.id;

-- ============================================================
-- PART 2: Form (View) with aliases and column order
-- ============================================================
DROP VIEW IF EXISTS v_rent_card;
CREATE VIEW v_rent_card AS
SELECT c.name      AS "Клиент",
       t.name      AS "Инструмент",
       r.rent_date AS "Выдано",
       r.deposit   AS "Залог"
FROM rentals r
JOIN clients c ON r.client_id = c.id
JOIN tools t ON r.tool_id = t.id;

SELECT * FROM v_rent_card;

-- Sorting by alias
SELECT * FROM v_rent_card ORDER BY "Залог" DESC;

-- ============================================================
-- PART 3: Number and Date Formatting
-- ============================================================
-- Deposit as percentage of tool price: raw, rounded, integer
SELECT r.id,
       r.deposit * 100.0 / t.price_per_day           AS pct_raw,
       ROUND(r.deposit * 100.0 / t.price_per_day, 1) AS pct,
       CAST(ROUND(r.deposit * 100.0 / t.price_per_day) AS INTEGER) AS pct_int
FROM rentals r
JOIN tools t ON r.tool_id = t.id;

-- Date formatting: month and "Russian" format
SELECT r.id, r.rent_date,
       substr(r.rent_date, 1, 7) AS month,
       substr(r.rent_date, 9, 2) || '.' || substr(r.rent_date, 6, 2) || '.' ||
       substr(r.rent_date, 1, 4) AS ru
FROM rentals r;

-- ============================================================
-- PART 4: Concatenation
-- ============================================================
-- Simple concatenation
SELECT c.name || ' — ' || t.name AS who
FROM rentals r
JOIN clients c ON r.client_id = c.id
JOIN tools t ON r.tool_id = t.id;

-- Trap: concatenation with NULL loses the whole column
SELECT r.id, 'вернул ' || r.return_date AS status
FROM rentals r;

-- Fix with CASE
SELECT r.id,
       CASE WHEN r.return_date IS NULL THEN 'на руках'
            ELSE 'вернул ' || r.return_date END AS status
FROM rentals r;

-- Full card with concatenation and CASE
SELECT c.name || ' · ' || t.name || ' — ' ||
       CASE WHEN r.return_date IS NULL THEN 'на руках'
            ELSE 'вернул ' || r.return_date END AS card
FROM rentals r
JOIN clients c ON r.client_id = c.id
JOIN tools t ON r.tool_id = t.id;

-- ============================================================
-- PART 5: Modifying the Form
-- ============================================================
-- Recreate the form with a new column (Status)
DROP VIEW IF EXISTS v_rent_card;
CREATE VIEW v_rent_card AS
SELECT c.name AS "Клиент",
       t.name AS "Инструмент",
       CASE WHEN r.return_date IS NULL THEN 'на руках'
            ELSE 'вернул ' || r.return_date END AS "Статус",
       r.deposit   AS "Залог",
       r.rent_date AS "Выдано"
FROM rentals r
JOIN clients c ON r.client_id = c.id
JOIN tools t ON r.tool_id = t.id;

SELECT * FROM v_rent_card;

-- Selecting a subset of columns, sorted by alias
SELECT "Клиент", "Статус" FROM v_rent_card ORDER BY "Залог" DESC;

-- ============================================================
-- PART 6: Three Forms of the Database
-- ============================================================

-- Form 1: Price list
DROP VIEW IF EXISTS v_price_list;
CREATE VIEW v_price_list AS
SELECT category AS "Категория",
       name AS "Инструмент",
       CAST(ROUND(price_per_day) AS INTEGER) AS "Цена"
FROM tools;

SELECT * FROM v_price_list ORDER BY "Цена" DESC;

-- Form 2: Rental card (already created in Part 5)

-- Form 3: Client summary
DROP VIEW IF EXISTS v_client_summary;
CREATE VIEW v_client_summary AS
SELECT c.name AS "Клиент",
       COALESCE(c.phone, 'не указан') AS "Телефон",
       COUNT(r.id) AS "Выдач",
       SUM(r.deposit) AS "Сумма залогов"
FROM clients c
LEFT JOIN rentals r ON r.client_id = c.id
GROUP BY c.id, c.name;

SELECT * FROM v_client_summary;