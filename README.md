# Waste Collection and Recycling Management System

A database-driven project for organizing waste collection requests, scheduling collection work, recording completed collections, and tracking recycling activities. The project uses **MySQL** for data storage and a **Flask** web application for day-to-day interaction with the database.

The repository also includes SQL scripts demonstrating database design, data manipulation, queries, indexing, stored procedures, triggers, security, transactions, concurrency control, and recovery verification.

## Features

- Maintain residents, employees, vehicles, and waste categories.
- Record waste collection requests and their current status.
- Schedule collections by assigning an employee and vehicle.
- Record completed collections and their actual collected weight.
- Record recycling activities linked to collections and recycling centers.
- View dashboard summaries, recent requests, and reports through the web application.
- Explore transaction handling, ACID properties, and concurrent database operations using separate SQL demonstrations.

## Technology

- **Database:** MySQL 8.0 (InnoDB, `utf8mb4`)
- **Database tools:** MySQL Workbench or MySQL command-line client
- **Web application:** Python, Flask, HTML templates
- **Database connection:** `mysql-connector-python`
- **Configuration:** `python-dotenv` (`website/.env`)

> MySQL 8.0 is recommended because the database schema uses the `utf8mb4_0900_ai_ci` collation and MySQL CHECK constraints.

## Repository structure

```text
Database2026-final_project/
├── data/           # Sample records for the database
├── database/       # Database schema and table definitions
├── design/         # ER diagram and database design materials
├── indexes/        # Index definitions and related experiments
├── procedures/     # Stored procedure implementations
├── queries/        # SQL queries and database operations
├── recovery/       # Verification of a restored database
├── security/       # User privileges and access-control scripts
├── transactions/   # Transaction, ACID, and concurrency scripts
├── triggers/       # Database trigger implementations
├── website/        # Flask web application and templates
└── README.md
```

The folders keep each part of the project separate so that the database implementation, demonstrations, and web interface can be reviewed independently.

## Getting started

### 1. Prerequisites

Install the following on your computer:

1. **MySQL Server 8.0** (running locally or on an accessible server).
2. **MySQL Workbench** (recommended for running and reviewing the SQL scripts).
3. **Python 3** and `pip` for the website.
4. **Git** if you want to clone the repository.

You also need MySQL credentials with permission to create the project database. Use a separate local/test database, not one containing important data.

### 2. Download the project

```bash
git clone https://github.com/Sakhawat-Hosen111/Database2026-final_project.git
cd Database2026-final_project
```

Alternatively, download the repository ZIP from GitHub and extract it.

### 3. Create the database

Open **MySQL Workbench**, connect to your local MySQL server, and open:

```text
database/schema.sql
```

Execute the script. It creates the database named `waste_management` and defines its nine tables, including primary keys, foreign keys, UNIQUE constraints, CHECK constraints, and InnoDB table settings.

**Important:** `database/schema.sql` contains `DROP TABLE IF EXISTS` statements and temporarily disables foreign-key checks. **Running it again on a populated database can delete existing project records.** Run it only for a fresh setup or an intentionally reset test database.

To confirm that the tables exist, run:

```sql
USE waste_management;
SHOW TABLES;
```

### 4. Load the sample data

After creating the schema, open:

```text
data/sample_data.sql
```

Execute it **once, on empty tables**. The sample data script contains 155 demonstration records across the nine tables.

Do not repeatedly run it on the same database: duplicate primary keys and unique values can cause errors. If an insert fails while its transaction is open, stop and issue `ROLLBACK` before investigating the error.

A simple verification query is:

```sql
USE waste_management;
SELECT COUNT(*) AS total_residents FROM residents;
SELECT COUNT(*) AS total_requests FROM collection_requests;
SELECT COUNT(*) AS total_vehicles FROM vehicles;
```

For the original sample data, these values start at **20 residents, 35 requests, and 8 vehicles**. Counts may change after using the application or running transaction demonstrations.

### 5. Set up the Flask website

Open a terminal in the repository and enter the `website` directory:

```bash
cd website
python -m venv .venv
```

Activate the virtual environment.

**Windows PowerShell:**

```powershell
.\.venv\Scripts\Activate.ps1
```

**macOS / Linux:**

```bash
source .venv/bin/activate
```

Install the dependencies listed by the project:

```bash
python -m pip install -r requirements.txt
```

Next, make a local copy of `website/.env.example` named `website/.env`. Edit the values to match your MySQL server:

```dotenv
DB_HOST=127.0.0.1
DB_USER=your_database_user
DB_PASSWORD=your_database_password
DB_NAME=waste_management
```

Replace the example username and password with real credentials. The application reads these four values from the local `.env` file. `DB_PASSWORD` must not be left empty. **Never commit your real `.env` or database passwords to GitHub.**

### 6. Run the website

While your terminal is inside `website/` with the virtual environment active, run:

```bash
python app.py
```

Open **http://127.0.0.1:5000** in your browser. The application also attempts to open this address automatically.

The website connects to the `waste_management` database and provides management pages for residents, employees, vehicles, requests, scheduling, collection records, and recycling, along with reports and a dashboard.

Two useful checks are:

- **http://127.0.0.1:5000/api/health** — database connectivity check (returns `"status": "ok"` when working).
- **http://127.0.0.1:5000/api/dashboard** — dashboard data in JSON format.

To stop the local server, press **Ctrl+C** in the terminal.

## Using the system

A typical waste collection workflow is:

1. **Residents:** Add or review a resident record.
2. **Collection requests:** Create a request associated with a resident and waste category.
3. **Scheduling:** Assign an employee and an available vehicle to a request.
4. **Collection records:** Record the actual collected weight when the collection is completed.
5. **Recycling:** Record the recycled amount, recycling center, and related collection details.
6. **Reports and dashboard:** Review request statuses, collected/recycled weights, and other summaries.

The data is stored in MySQL, so changes made through the website are reflected in database queries and dashboard summaries. Some operations require related records (such as residents, categories, employees, or vehicles) to exist first.

## Database design

The database uses nine related tables:

| Table | Purpose |
| --- | --- |
| `residents` | Resident contact and address information |
| `employees` | Employee details and job roles |
| `vehicles` | Collection vehicles, capacities, and availability |
| `waste_categories` | Types of waste and recycling eligibility |
| `collection_requests` | Requests submitted by residents |
| `collection_schedules` | Assigned employee, vehicle, date, and schedule status |
| `collection_records` | Completed collections and actual collected weights |
| `recycling_centers` | Recycling center information and capacities |
| `recycling_records` | Recycling activities linked to collections and centers |

Main relationships include resident-to-requests, request-to-schedules, schedule-to-collection-record, and collection-record-to-recycling-records. Foreign keys link the tables; a UNIQUE constraint on `collection_records.schedule_id` allows at most one collection record for each schedule.

The full schema is in `database/schema.sql`, and the graphical database design is in `design/`.

## SQL scripts and demonstrations

Beyond the basic setup, the repository contains modules for exploring database concepts. These are **not all required to start the website**.

| Folder | What to expect | How to use it |
| --- | --- | --- |
| `queries/` | Retrieval and analysis queries | Open individual files in Workbench and run the required statements. |
| `indexes/` | Index definitions and performance demonstrations | Review the indexes before applying them to a database. |
| `procedures/` | Stored procedures | Create the routines using the supplied SQL; run procedure calls only when needed. |
| `triggers/` | Trigger definitions | Review each trigger before installing it; triggers may affect later INSERT/UPDATE/DELETE operations. |
| `security/` | Users, privileges, and access control | Run only with appropriate administrator permissions, preferably on a local test instance. |
| `transactions/` | Multi-step SQL transactions and ACID/concurrency tests | Run sections in order and follow the session-specific instructions. |
| `recovery/` | Checks of a restored copy of the database | Create/restore the comparison database first; then run the verification queries. |

### Transaction management

`transactions/transaction_management.sql` includes demonstrations for:

- Scheduling a collection and updating its request and vehicle.
- Completing a collection and releasing the vehicle.
- Recording recycling while checking the collected and recycled weights.
- Using `SAVEPOINT` and `ROLLBACK TO SAVEPOINT`.

These operations can **change real records**. Use the included selection, validation, and output checks. Run them in the documented order rather than executing unrelated sections or repeating the whole file.

### ACID properties and concurrency control

- `transactions/acid_properties.sql` demonstrates Atomicity, Consistency, Isolation, and Durability.
- `transactions/concurrency_control.sql` demonstrates competing vehicle reservations, concurrent weight updates, deadlock handling, and isolation levels.

Some demonstrations explicitly require **two separate MySQL Workbench connections** (Session A and Session B). A new SQL tab in the same connection does not create an independent database session. Follow the comments in each script, stop at the indicated points, and commit or roll back in the specified order. Make sure test records are restored after the demonstration.

**Do not run these multi-session scripts in one uninterrupted execution.**

### Recovery verification

`recovery/verify_recovery.sql` compares:

- Original database: `waste_management`
- Restored comparison database: `waste_management_restore_test`

It checks table existence, record counts, storage engines, and constraints. **This script verifies a restored database; it does not create the restored database or perform a backup itself.** Set up a separate restored copy first using your preferred MySQL backup/restore process, then execute the verification statements.

Matching record counts are useful evidence but do not prove that every value in every record is identical.

## Common problems

| Problem | What to check |
| --- | --- |
| `Access denied for user` | Verify `DB_USER`, `DB_PASSWORD`, and MySQL permissions in `website/.env`. |
| Dashboard shows database unavailable | Confirm MySQL Server is running, database `waste_management` exists, and all `.env` values are correct. |
| `ModuleNotFoundError` when starting Flask | Activate the virtual environment and run `python -m pip install -r requirements.txt` inside `website/`. |
| `Table doesn't exist` | Run the schema and sample data steps first; confirm the database name is correct. |
| Duplicate key error during sample import | The script is intended for a fresh database and should be run only once. |
| SQL test waits or reports a lock timeout | Check whether another connection has an open transaction. Follow the Session A / Session B sequence; do not blindly rerun statements. |
| Recovery queries report missing tables | Confirm the separate `waste_management_restore_test` database has been created and populated before running the comparison. |

## Team contributions

This project was developed collaboratively, with separate responsibilities:

- **Hosen Sakhawat (Team Leader):** Database architecture, ER diagram, schema, transaction management, ACID properties, concurrency control, recovery verification, and final GitHub integration.
- **Jiarul:** Sample data, DML, relational algebra, normalization verification, and website-related development.
- **Rahmat:** SQL queries, database security, stored procedures, triggers, and indexing.

## Notes

- This is an academic database project intended for development, demonstrations, and learning.
- Start with a fresh local database if you want reproducible sample results.
- Check the SQL file comments before running demonstrations; some statements modify records, alter database objects, or require multiple sessions.
- Keep credentials and any sensitive database exports outside version control.

---

**Repository:** https://github.com/Sakhawat-Hosen111/Database2026-final_project
