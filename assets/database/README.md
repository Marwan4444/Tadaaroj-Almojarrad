# Employee Database (not included in this repository)

This folder is expected to contain the SQLite database used by the app:

```
assets/database/salary_system.db
```

> ⚠️ **This file is intentionally NOT committed to the public repository.**
> The production database contains **real employee personal data**
> (names, SAP IDs, birth dates, hire dates, regions, sectors, job titles)
> for tens of thousands of employees and must be handled as confidential.

## Providing the database locally

To build and run the app with real data, place the database file at:

```
assets/database/salary_system.db
```

The app reads it from the Flutter asset bundle on first launch and copies it
to the application documents directory.

## Expected schema

The database must contain at least the following tables:

```sql
CREATE TABLE employees (
  sap_id     INTEGER PRIMARY KEY,
  name       TEXT NOT NULL,
  hire_date  TEXT,
  birth_date TEXT,
  region     TEXT,
  sector     TEXT,
  job_title  TEXT
);

CREATE TABLE bonus_rules (
  -- progression / allowance rule definitions
  ...
);
```

If the file is missing, the app still builds and runs, but it starts with an
empty employee directory (created automatically at runtime).
