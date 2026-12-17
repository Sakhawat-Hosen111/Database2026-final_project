from flask import Blueprint, flash, redirect, render_template, request, url_for
from mysql.connector import Error
from db import execute, fetch_all

bp = Blueprint("recycling", __name__, url_prefix="/recycling")


# Save a recycling batch; database triggers check its weight rules.
@bp.post("/add")
def add_record():
    # The collection, center and employee IDs link this batch to existing records.
    try:
        values = (
            request.form.get("collection_id", type=int),
            request.form.get("center_id", type=int),
            request.form.get("employee_id", type=int),
            request.form.get("recycling_date", ""),
            float(request.form.get("recycled_weight_kg", "0")),
            request.form.get("remarks", "").strip() or None,
        )
        if not all(values[:4]) or values[4] <= 0:
            raise ValueError
        execute(
            "INSERT INTO recycling_records (collection_id, center_id, employee_id, recycling_date, recycled_weight_kg, remarks) VALUES (%s, %s, %s, %s, %s, %s)",
            values,
        )
        flash("Recycling record saved.", "success")
    except ValueError:
        flash("Complete the fields and enter a positive recycled weight.", "error")
    except Error:
        flash("Could not save the record. The recycled weight may exceed the collected weight.", "error")
    return redirect(url_for("recycling.index"))


# Add a recycling center to the existing center table.
@bp.post("/centers")
def add_center():
    try:
        values = (
            request.form.get("center_name", "").strip(),
            request.form.get("location", "").strip(),
            float(request.form.get("daily_capacity_kg", "0")),
            request.form.get("contact_number", "").strip(),
        )
        if not all(values) or values[2] <= 0:
            raise ValueError
        execute(
            "INSERT INTO recycling_centers (center_name, location, daily_capacity_kg, contact_number) VALUES (%s, %s, %s, %s)",
            values,
        )
        flash("Recycling center added.", "success")
    except ValueError:
        flash("Enter valid center details and a positive daily capacity.", "error")
    except Error:
        flash("Could not add the recycling center.", "error")
    return redirect(url_for("recycling.index"))


# Show recycling records and the centers that receive collected waste.
@bp.get("/")
def index():
    collections = fetch_all("""
        SELECT c.collection_id, r.full_name, c.actual_weight_kg
        FROM collection_records c
        JOIN collection_schedules s ON s.schedule_id = c.schedule_id
        JOIN collection_requests q ON q.request_id = s.request_id
        JOIN residents r ON r.resident_id = q.resident_id
        ORDER BY c.collection_id DESC
    """)
    centers = fetch_all("SELECT * FROM recycling_centers ORDER BY center_name")
    employees = fetch_all("SELECT employee_id, full_name FROM employees ORDER BY full_name")
    records = fetch_all("""
        SELECT rr.recycling_id, rr.recycling_date, rr.recycled_weight_kg,
               c.collection_id, rc.center_name, e.full_name AS employee_name
        FROM recycling_records rr
        JOIN collection_records c ON c.collection_id = rr.collection_id
        JOIN recycling_centers rc ON rc.center_id = rr.center_id
        JOIN employees e ON e.employee_id = rr.employee_id
        ORDER BY rr.recycling_date DESC, rr.recycling_id DESC
    """)
    return render_template(
        "recycling.html", collections=collections, centers=centers,
        employees=employees, records=records
    )
