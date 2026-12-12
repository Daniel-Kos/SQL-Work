-- ============================================================
-- PR21. Field Constraints, Numbers, and Dates (SQLite)
-- ============================================================

-- ============================================================
-- PART 1: Constraints (NOT NULL, DEFAULT, UNIQUE, CHECK)
-- ============================================================
DROP TABLE IF EXISTS payments;
CREATE TABLE payments (
  id        INTEGER PRIMARY KEY,
  rental_id INTEGER NOT NULL REFERENCES rentals(id),
  amount    REAL    NOT NULL CHECK (amount > 0),
  method    TEXT    NOT NULL CHECK (method IN ('наличные', 'карта', 'перевод')),
  receipt   TEXT    UNIQUE,
  paid_at   TEXT    NOT NULL DEFAULT (date('now'))
);

INSERT INTO payments (rental_id, amount, method, receipt)
VALUES (1, 500, 'карта', 'ЧК-0001');

INSERT INTO payments (rental_id, amount, method)
VALUES (3, 100, 'наличные'); -- paid_at gets DEFAULT

INSERT INTO payments (rental_id, amount, method, receipt)
VALUES (2, 400, 'карта', NULL); -- UNIQUE allows multiple NULLs

SELECT * FROM payments;

-- ============================================================
-- PART 2: Violation Attempts
-- ============================================================
-- 1: Missing amount (NOT NULL)
INSERT INTO payments (rental_id, method) VALUES (2, 'наличные');
-- Error: NOT NULL constraint failed: payments.amount

-- 2: Explicit NULL (NOT NULL)
INSERT INTO payments (rental_id, amount, method) VALUES (2, NULL, 'наличные');
-- Error: NOT NULL constraint failed: payments.amount

-- 3: Negative amount (CHECK)
INSERT INTO payments (rental_id, amount, method, receipt)
VALUES (4, -400, 'наличные', 'ЧК-0004');
-- Error: CHECK constraint failed: amount > 0

-- 4: Invalid method (CHECK)
INSERT INTO payments (rental_id, amount, method) VALUES (4, 300, 'бартер');
-- Error: CHECK constraint failed: method IN ('наличные', 'карта', 'перевод')

-- 5: Duplicate receipt (UNIQUE)
INSERT INTO payments (rental_id, amount, method, receipt)
VALUES (4, 300, 'перевод', 'ЧК-0001');
-- Error: UNIQUE constraint failed: payments.receipt

-- 6: UPDATE passes the same checks
UPDATE payments SET method = 'бартер' WHERE id = 1;
-- Error: CHECK constraint failed: method IN ('наличные', 'карта', 'перевод')

-- ============================================================
-- PART 3: ALTER TABLE
-- ============================================================
-- Add column with DEFAULT and CHECK
ALTER TABLE payments ADD COLUMN tip REAL NOT NULL DEFAULT 0 CHECK (tip >= 0);
SELECT id, amount, tip FROM payments;

-- Drop column (SQLite >= 3.35)
ALTER TABLE payments DROP COLUMN tip;

-- Attempt to add constraint (fails in SQLite)
ALTER TABLE payments ADD CONSTRAINT chk_amount CHECK (amount <= 100000);
-- Error: near "CONSTRAINT": syntax error

-- ============================================================
-- PART 4: Number Display
-- ============================================================
SELECT 10 / 3;      -- 3 (integer division)
SELECT 10.0 / 3;    -- 3.3333333333333335 (float division)

SELECT AVG(amount) FROM payments;             -- 333.3333333333333
SELECT ROUND(AVG(amount), 2) FROM payments;   -- 333.33

SELECT CAST(400.9 AS INTEGER);    -- 400 (truncates)
SELECT printf('%.2f', amount) FROM payments LIMIT 3; -- 500.00, 100.00, 400.00

-- ============================================================
-- PART 5: Date Display and Trap
-- ============================================================
SELECT id, rent_date, strftime('%d.%m.%Y', rent_date) FROM rentals ORDER BY id;

SELECT id, rent_date, return_date,
       julianday(return_date) - julianday(rent_date) AS days
FROM rentals WHERE return_date IS NOT NULL;

SELECT id, rent_date, date(rent_date, '+14 days') AS due FROM rentals ORDER BY id;

-- Trap: string comparison
SELECT COUNT(*) FROM rentals WHERE rent_date >= '2026-11-05';   -- 2
SELECT COUNT(*) FROM rentals WHERE rent_date >= '05.11.2026';   -- 5 (wrong)

-- ============================================================
-- PART 6: Custom Table with Constraints
-- ============================================================
DROP TABLE IF EXISTS reviews;
CREATE TABLE reviews (
    id          INTEGER PRIMARY KEY,
    client_id   INTEGER NOT NULL REFERENCES clients(id),
    rating      INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment     TEXT DEFAULT 'Нет комментария',
    review_date TEXT NOT NULL DEFAULT (date('now'))
);

INSERT INTO reviews (client_id, rating) VALUES (1, 5);
INSERT INTO reviews (client_id, rating, comment) VALUES (2, 3, 'Хорошо');

-- Violation attempt (rating out of range)
INSERT INTO reviews (client_id, rating) VALUES (3, 6);
-- Error: CHECK constraint failed: rating >= 1 AND rating <= 5

SELECT * FROM reviews;