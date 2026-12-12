-- ============================================================
-- PR22. Control Point: Shift in the Rental Shop (SQLite)
-- ============================================================

PRAGMA foreign_keys = ON;

-- ============================================================
-- PART 1: Create and fill the rentals archive
-- ============================================================
DROP TABLE IF EXISTS rentals_archive;
CREATE TABLE rentals_archive (
  id          INTEGER PRIMARY KEY,
  client_id   INTEGER NOT NULL,
  tool_id     INTEGER NOT NULL,
  rent_date   TEXT NOT NULL,
  return_date TEXT NOT NULL,   -- archive stores only closed rentals
  deposit     INTEGER NOT NULL
);

-- Copy closed rentals (where return_date is not NULL)
INSERT INTO rentals_archive (id, client_id, tool_id, rent_date, return_date, deposit)
SELECT id, client_id, tool_id, rent_date, return_date, deposit
FROM rentals
WHERE return_date IS NOT NULL;

-- Check: numbers must match
SELECT COUNT(*) AS closed_rentals FROM rentals WHERE return_date IS NOT NULL;
SELECT COUNT(*) AS archived_rentals FROM rentals_archive;
-- Both return 3

-- ============================================================
-- PART 2: Add column and update by rule
-- ============================================================
ALTER TABLE tools ADD COLUMN qty INTEGER NOT NULL DEFAULT 1;

-- Check: column added to all rows
SELECT id, name, price_per_day, qty FROM tools ORDER BY id;

-- Step 1: See who will be affected
SELECT id, name, price_per_day FROM tools WHERE price_per_day >= 150;
-- Returns tools 1 and 5

-- Step 2: Update using the same WHERE
UPDATE tools SET qty = 2 WHERE price_per_day >= 150;

-- Check: affected rows and final state
SELECT changes() AS affected_rows; -- Returns 2
SELECT id, name, qty FROM tools ORDER BY id;

-- ============================================================
-- PART 3: Reports
-- ============================================================
-- Report 1: Rentals currently on hand
SELECT r.id, c.name AS client, t.name AS tool, r.rent_date
FROM rentals r
JOIN clients c ON r.client_id = c.id
JOIN tools t   ON r.tool_id = t.id
WHERE r.return_date IS NULL
ORDER BY r.rent_date;

-- Report 2: Payments by method
SELECT method, COUNT(*) AS payment_count, ROUND(SUM(amount), 2) AS total_amount
FROM payments
GROUP BY method
ORDER BY total_amount DESC;

-- Report 3: Top-3 rentals by deposit
SELECT t.name AS tool, r.deposit
FROM rentals r
JOIN tools t ON r.tool_id = t.id
ORDER BY r.deposit DESC
LIMIT 3;

-- Report 4: Clients without phone
SELECT id, name FROM clients WHERE phone IS NULL;

-- Report 5: Tools with more than 1 rental (GROUP BY HAVING)
SELECT t.name AS tool, COUNT(r.id) AS rental_count
FROM tools t
JOIN rentals r ON t.id = r.tool_id
GROUP BY t.id, t.name
HAVING COUNT(r.id) > 1;

-- ============================================================
-- PART 4: Delete closed items with rollback guarantee
-- ============================================================
-- Attempt 1: Delete closed rentals without deleting payments (will fail)
BEGIN;
DELETE FROM rentals WHERE return_date IS NOT NULL;
-- Error: FOREIGN KEY constraint failed
SELECT COUNT(*) FROM rentals; -- Returns 5 (nothing deleted)
ROLLBACK;

-- Successful path: move payments to archive first, then delete rentals
BEGIN;

-- 1: Archive payments for closed rentals
CREATE TABLE payments_archive (
  id        INTEGER PRIMARY KEY,
  rental_id INTEGER NOT NULL,
  amount    REAL    NOT NULL,
  method    TEXT    NOT NULL,
  receipt   TEXT,
  paid_at   TEXT    NOT NULL
);

INSERT INTO payments_archive (id, rental_id, amount, method, receipt, paid_at)
SELECT p.id, p.rental_id, p.amount, p.method, p.receipt, p.paid_at
FROM payments p
JOIN rentals r ON p.rental_id = r.id
WHERE r.return_date IS NOT NULL;

-- 2: Delete payments for closed rentals
DELETE FROM payments WHERE rental_id IN (SELECT id FROM rentals_archive);
-- Affected rows: 2

-- 3: Delete the closed rentals
DELETE FROM rentals WHERE return_date IS NOT NULL;
-- Affected rows: 3

COMMIT;

-- Checks after transaction
SELECT COUNT(*) AS active_rentals FROM rentals;            -- Returns 2
SELECT COUNT(*) AS archived_rentals FROM rentals_archive;  -- Returns 3
SELECT COUNT(*) AS active_payments FROM payments;          -- Returns 1
SELECT COUNT(*) AS archived_payments FROM payments_archive;-- Returns 2

-- Attempt to delete a client with active rental (will fail)
DELETE FROM clients WHERE id = 1;
-- Error: FOREIGN KEY constraint failed

-- Delete a client without rentals (will succeed)
DELETE FROM clients WHERE id = 3;

-- ============================================================
-- PART 5: Final Control Checks (Shift Closed)
-- ============================================================
SELECT COUNT(*) AS active_rentals FROM rentals;
SELECT COUNT(*) AS archived_rentals FROM rentals_archive;
SELECT COUNT(*) AS active_payments FROM payments;
SELECT COUNT(*) AS archived_payments FROM payments_archive;