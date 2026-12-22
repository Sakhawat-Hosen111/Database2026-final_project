from pathlib import Path
import mysql.connector
from dotenv import dotenv_values

config = dotenv_values(
    Path(__file__).with_name(".env"),
    interpolate=False
)


# Open a connection using the local database settings.
def connect():
    required = ("DB_HOST", "DB_USER", "DB_PASSWORD", "DB_NAME")
    missing = [key for key in required if not config.get(key)]

    if missing:
        raise RuntimeError(
            f"Missing database settings: {', '.join(missing)}"
        )

    return mysql.connector.connect( #connect web 
        host=config["DB_HOST"],
        user=config["DB_USER"],
        password=config["DB_PASSWORD"],
        database=config["DB_NAME"],
        connection_timeout=5,
    )


# Return one row for simple database lookups.
def fetch_one(sql, params=()):
    conn = connect()
    try:
        cursor = conn.cursor(dictionary=True)
        try:
            cursor.execute(sql, params)
            return cursor.fetchone()
        finally:
            cursor.close()
    finally:
        conn.close()


# Return multiple rows for tables and reports.
def fetch_all(sql, params=()): # run sql query
    conn = connect()
    try:
        cursor = conn.cursor(dictionary=True)
        try:
            cursor.execute(sql, params)
            return cursor.fetchall() #show results
        finally:
            cursor.close()
    finally:
        conn.close()


# Load dashboard statistics and summaries in one connection.
def fetch_dashboard_data():
    conn = connect()

    try:
        cursor = conn.cursor(dictionary=True)

        try:
            queries = {
                "total_residents":
                    "SELECT COUNT(*) AS total FROM residents",

                "total_employees":
                    "SELECT COUNT(*) AS total FROM employees",

                "available_vehicles":
                    "SELECT COUNT(*) AS total FROM vehicles "
                    "WHERE status = 'Available'",

                "total_requests":
                    "SELECT COUNT(*) AS total FROM collection_requests",

                "pending_requests":
                    "SELECT COUNT(*) AS total FROM collection_requests "
                    "WHERE status = 'Pending'",

                "completed_collections":
                    "SELECT COUNT(*) AS total FROM collection_records",

                "total_collected_kg":
                    "SELECT COALESCE(SUM(actual_weight_kg), 0) AS total "
                    "FROM collection_records",

                "total_recycled_kg":
                    "SELECT COALESCE(SUM(recycled_weight_kg), 0) AS total "
                    "FROM recycling_records",
            }

            dashboard = {}

            for name, sql in queries.items():
                cursor.execute(sql)
                value = cursor.fetchone()["total"]

                if name.endswith("_kg"):
                    dashboard[name] = float(value or 0)
                else:
                    dashboard[name] = int(value or 0)

            cursor.execute("""
                SELECT status, COUNT(*) AS total
                FROM collection_requests
                GROUP BY status
                ORDER BY FIELD(
                    status,
                    'Pending',
                    'Scheduled',
                    'Collected',
                    'Cancelled'
                )
            """)
            dashboard["status_summary"] = cursor.fetchall()

            cursor.execute("""
                SELECT
                    q.request_id,
                    r.full_name,
                    w.category_name,
                    q.pickup_address,
                    q.estimated_weight_kg,
                    DATE_FORMAT(
                        q.request_date, '%Y-%m-%d %H:%i'
                    ) AS request_date,
                    q.status
                FROM collection_requests q
                JOIN residents r
                    ON q.resident_id = r.resident_id
                JOIN waste_categories w
                    ON q.category_id = w.category_id
                ORDER BY q.request_date DESC, q.request_id DESC
                LIMIT 8
            """)
            dashboard["recent_requests"] = cursor.fetchall()

            for request in dashboard["recent_requests"]:
                request["estimated_weight_kg"] = float(
                    request["estimated_weight_kg"]
                )

            cursor.execute("""
                SELECT
                    w.category_name,
                    COUNT(q.request_id) AS total_requests
                FROM waste_categories w
                LEFT JOIN collection_requests q
                    ON w.category_id = q.category_id
                GROUP BY w.category_id, w.category_name
                ORDER BY total_requests DESC, w.category_name
            """)
            dashboard["category_summary"] = cursor.fetchall()

            return dashboard

        finally:
            cursor.close()

    finally:
        conn.close()


# Run one INSERT, UPDATE or DELETE and commit it safely.
def execute(sql, params=()):
    conn = connect()
    try:
        cursor = conn.cursor()
        try:
            cursor.execute(sql, params)
            conn.commit()
            return cursor.lastrowid
        except Exception:
            conn.rollback()
            raise
        finally:
            cursor.close()
    finally:
        conn.close()
