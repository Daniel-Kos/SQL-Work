# PR22 Report: Control Point – Shift in the Rental Shop

## Control Numbers (Shift Closed)
- **Active rentals (on hand):** 2
- **Archived rentals:** 3
- **Active payments:** 1
- **Archived payments:** 2
- **Total payments before and after:** 3 (1 + 2 = 3, no money lost)

## Affected Rows
- **UPDATE** (`tools SET qty = 2`): 2 rows affected.
- **DELETE** (payments of closed rentals): 2 rows affected.
- **DELETE** (closed rentals): 3 rows affected.

## Real SQLite Error Messages
- **Attempt to delete closed rentals without deleting payments:**
  `FOREIGN KEY constraint failed`
- **Attempt to delete a client who has an active rental:**
  `FOREIGN KEY constraint failed`

## How Foreign Keys are Enabled in SQLite
Foreign key enforcement in SQLite is disabled by default for each new connection.
To enable it, the command `PRAGMA foreign_keys = ON;` must be executed at the beginning of the session or script. Without this, the `DELETE` operations would succeed silently, leaving orphaned records in the `payments` table.