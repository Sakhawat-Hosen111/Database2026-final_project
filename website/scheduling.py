from flask import Blueprint, flash, redirect, render_template, request, url_for
from mysql.connector import Error
from db import connect, fetch_all

bp = Blueprint("scheduling", __name__, url_prefix="/scheduling")


# Assign a pending request to an employee and an available vehicle.
@bp.route("/", methods=["GET", "POST"])
def index():
    if request.method == "POST":
        request_id = request.form.get("request_id", type=int)
        employee_id = request.form.get("employee_id", type=int)
        vehicle_id = request.form.get("vehicle_id", type=int)
        scheduled_at = request.form.get("scheduled_at", "").replace("T", " ")
        if len(scheduled_at) == 16:
            scheduled_at += ":00"

        # Save the schedule and related status changes as one transaction.
        conn = connect()
        cursor = conn.cursor(dictionary=True)
        try:
            cursor.execute(
                "SELECT status FROM collection_requests WHERE request_id=%s FOR UPDATE",
                (request_id,),
            )
            request_row = cursor.fetchone()
            cursor.execute(
                "SELECT status FROM vehicles WHERE vehicle_id=%s FOR UPDATE",
                (vehicle_id,),
            )
            vehicle = cursor.fetchone()

            if not request_row or request_row["status"] != "Pending":
                raise ValueError("Only pending requests can be scheduled.")
            if not vehicle or vehicle["status"] != "Available":
                raise ValueError("Choose an available vehicle.")
            if not employee_id or not scheduled_at:
                raise ValueError("Complete all scheduling fields.")

            cursor.execute(
                "INSERT INTO collection_schedules (request_id, employee_id, vehicle_id, scheduled_at, status) VALUES (%s, %s, %s, %s, 'Scheduled')",
                (request_id, employee_id, vehicle_id, scheduled_at),
            )
            cursor.execute(
                "UPDATE collection_requests SET status='Scheduled' WHERE request_id=%s",
                (request_id,),
            )
            cursor.execute(
                "UPDATE vehicles SET status='In Use' WHERE vehicle_id=%s",
                (vehicle_id,),
            )
            conn.commit()
            flash("Collection scheduled.", "success")
        except (Error, ValueError) as error:
            conn.rollback()
            flash(str(error) if isinstance(error, ValueError) else "Could not create the schedule.", "error")
        finally:
            cursor.close()
            conn.close()
        return redirect(url_for("scheduling.index"))

    # These dropdowns use the existing request, employee and vehicle records.
    requests = fetch_all(
        "SELECT request_id, pickup_address FROM collection_requests WHERE status='Pending' ORDER BY request_id"
    )
    employees = fetch_all("SELECT employee_id, full_name FROM employees ORDER BY full_name")
    vehicles = fetch_all(
        "SELECT vehicle_id, registration_number FROM vehicles WHERE status='Available' ORDER BY registration_number"
    )
    schedules = fetch_all("""
        SELECT s.schedule_id, r.full_name, s.scheduled_at, s.status,
               e.full_name AS employee_name, v.registration_number
        FROM collection_schedules s
        JOIN collection_requests q ON q.request_id = s.request_id
        JOIN residents r ON r.resident_id = q.resident_id
        JOIN employees e ON e.employee_id = s.employee_id
        JOIN vehicles v ON v.vehicle_id = s.vehicle_id
        ORDER BY s.scheduled_at DESC
    """)
    return render_template(
        "scheduling.html", requests=requests, employees=employees,
        vehicles=vehicles, schedules=schedules
    )
