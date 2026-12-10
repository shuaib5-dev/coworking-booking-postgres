# Learning Log

## Day 1: Setup (Dec 9, 2026)

### 1. Installed PostgreSQL 18.7
Installed the server, pgAdmin 4 and command line tools. Skipped Stack Builder.

### 2. Checked the version
```sql
select version();
```
```text
 PostgreSQL 18.7 on x86_64-windows, compiled by msvc-19.44.35230, 64-bit
```

### 3. Checked the date
```sql
select now();
```
```text
 2026-12-09 13:05:21.112955+05:30
```

### 4. Created the database
```sql
create database coworking;
```
```text
CREATE DATABASE
```

### 5. Viewed the created databases
```sql
\l
```
```text
                                                            List of databases
   Name    |  Owner   | Encoding | Locale Provider |      Collate       |       Ctype        | Locale | ICU Rules |   Access privileges
-----------+----------+----------+-----------------+--------------------+--------------------+--------+-----------+-----------------------
 coworking | postgres | UTF8     | libc            | English_India.1252 | English_India.1252 |        |           |
 postgres  | postgres | UTF8     | libc            | English_India.1252 | English_India.1252 |        |           |
 template0 | postgres | UTF8     | libc            | English_India.1252 | English_India.1252 |        |           | =c/postgres          +
           |          |          |                 |                    |                    |        |           | postgres=CTc/postgres
 template1 | postgres | UTF8     | libc            | English_India.1252 | English_India.1252 |        |           | =c/postgres          +
           |          |          |                 |                    |                    |        |           | postgres=CTc/postgres
```

### 6. Connected to the database
```sql
\c coworking
```
```text
You are now connected to database "coworking" as user "postgres".
```

### 7. Created the extension
```sql
create extension if not exists btree_gist;
```
```text
CREATE EXTENSION
```

### 8. Verified the extension
```sql
\dx
```
```text
                                    List of installed extensions
    Name    | Version | Default version |   Schema   |                  Description
------------+---------+-----------------+------------+-----------------------------------------------
 btree_gist | 1.8     | 1.8             | public     | support for indexing common datatypes in GiST
 plpgsql    | 1.0     | 1.0             | pg_catalog | PL/pgSQL procedural language
```

### Notes
I learned what btree_gist is:
btree_gist is an official PostgreSQL extension that allows standard scalar data types (like integers, text, and timestamps) to be used inside GiST (Generalized Search Tree) indexes.

## Day 2: Schema design and first full run (Dec 10, 2026)

### What I built
`sql/01_schema.sql` creates, in one transaction (`begin; ... commit;`):
- 2 enum types: `space_kind` (desk, meeting_room, private_office) and `booking_status` (awaiting_confirmation, booked, cancelled, completed)
- 4 tables: `members`, `spaces`, `bookings`, `booking_addons`
- Every table has audit columns: `is_active`, `created_by`, `created_at`, `last_updated_by`, `last_updated_at`
- `bookings.during` is a `tstzrange` with a check that it is not empty
- `booking_addons.booking_id` has `on delete cascade`

The script starts with a drop section in reverse dependency order (`booking_addons`, `bookings`, `members`, `spaces`, then the types), so it can be rerun any time.

### Result of the run (SQL Shell)
```text
BEGIN
DROP TABLE (x4)
DROP TYPE (x2)
CREATE TYPE (x2)
CREATE TABLE (x4)
COMMIT
```
Checked with `\dt`, `\d bookings` and `\d booking_addons`. Both foreign keys on `bookings` and the cascade foreign key on `booking_addons` show up as designed.

### Mistakes I made and fixed
| Mistake | What I learned |
|---|---|
| `get_random_uuid()` | The function is `gen_random_uuid()`. |
| `space_type enum space_kind` | An enum is already a type, so the column is just `space_type space_kind`. |
| Missing `;` after a `create table` | The next statement runs into it and the script fails. |
| `foreign key references ...` inline | Inline syntax is `references table(col)`. `foreign key (...)` is only for table-level constraints. |
| `drop type` before dropping tables that use it | Postgres blocks it. Tables must be dropped first, in reverse dependency order. |
| `psql` not recognized in PowerShell | The installer doesn't add its `bin` folder to PATH. Fix: add it to PATH or use the full path. |
| `\i` with a relative path in SQL Shell | SQL Shell doesn't start in the project folder. Use the full path with forward slashes. |

### Things I learned
- Postgres has no `create type if not exists`, so enums need a drop-then-create section.
- DDL is transactional in Postgres, so a failed script leaves nothing half-built. In MySQL each `create` commits immediately.
- `drop ... if exists` prints a NOTICE instead of failing.
- psql warns that the console code page (437) differs from Windows (1252). It only matters for non-ASCII text.
- `\d table` shows columns, indexes, check constraints, foreign keys, and which tables reference it.
- Postgres does not automatically index foreign key columns. I will add those indexes in the tuning phase.

### Design decisions
- UUID primary keys on the main tables, and an identity column on `booking_addons`.
- `is_active` is a `boolean` on every table.
- `created_by` and `last_updated_by` are supplied by the application or procedure. The timestamps will be set by procedures or triggers (to compare on Day 3 or 4).
- Added `awaiting_confirmation` to `booking_status` and made it the default.

### Questions I needed to answer myself
1. Why is one `tstzrange` column better than separate start and end columns?
   - A single `tstzrange` column treats the start and end times as one complete unit. PostgreSQL can reject invalid ranges automatically, and it lets me block overlapping double bookings with one exclusion constraint on a single index (I will prove this on Day 3).
2. `now()` vs `clock_timestamp()` for audit columns: which one and why?
   - `now()` captures when the transaction started, while `clock_timestamp()` captures the real-time clock at that exact split-second. However, `now()` is still preferred for audit columns because in database design, grouping all rows modified by one business action under the same timestamp is more valuable than tracking millisecond differences during execution. `clock_timestamp()` is the right choice when measuring elapsed time inside a procedure.

### Still open for Day 3
- Exclusion constraint to prevent overlapping bookings for the same space (not added yet, on purpose)
- Which statuses should block a slot (awaiting_confirmation, booked, completed, cancelled)?
- Seed data and the overlap experiment