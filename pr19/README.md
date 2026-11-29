# PR19 Report: Database Project File and Access

## How to Run the Project File
In the SQLite CLI, the command is: `.read pr19.sql`.
In a GUI client (DB Browser for SQLite), open the file and click "Execute SQL" or press F5.

## Verification Counts (Two Full Runs)
Run 1: clients = 3, tools = 5, rentals = 6, on_hands = 2.
Run 2: clients = 3, tools = 5, rentals = 6, on_hands = 2.
(The numbers are identical, confirming the script is rerunnable.)

## Part 2 Experiments
- **Experiment 1 (CREATE without DROP):** Error: `table clients already exists`. Fix: the CHISTKA section must run first.
- **Experiment 2 (DROP parent before child with FK on):** Error: `FOREIGN KEY constraint failed`. Fix: drop child tables first.
- **Experiment 3 (Create child before parent):** Error on first INSERT: `no such table: main.clients`. Fix: create parent tables first.

## Part 3 Access (SQLite read-only session)
SQLite has no users or roles. Access is controlled by the OS. The equivalent of a "read-only user" is opening the database in read-only mode.
- **Read-only connection:** `file:pr19.db?mode=ro`
- **Allowed:** `SELECT COUNT(*) FROM clients;` returns `3`.
- **Denied:** `INSERT INTO clients VALUES (4, 'Test', NULL);` returns `OperationalError: attempt to write a readonly database`.