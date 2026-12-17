from flask import Blueprint, flash, redirect, render_template, request, url_for
from mysql.connector import Error
from db import connect, fetch_all

bp = Blueprint("collection_records", __name__, url_prefix="/collections")


# Record the measured weight and complete the assigned collection.
@bp.route("/", methods=["GET", "POST"])
def index():
    if request.method == "POST":
        schedule_id = request.form.get("schedule_id", type=int)
        remarks = request.form.get("remarks", "").strip() or None

        try:
            weight = float(request.form.get("actual_weight_kg", "0"))
            if not schedule_id or weight <= 0:
                raise ValueError
        except ValueError:
            flash("Choose a schedule and enter a positive collected weight.", "error")
            return redirect(url_for("collection_records.index"))

        # A schedule can have only one collection record, so keep these updates together.
        conn = connect()
        cursor = conn.cursor(dictionary=True)
        try:
            cursor.execute(
                "SELECT request_id, vehicle_id, status FROM collection_schedules WHERE schedule_id=%s FOR UPDATE",
                (schedule_id,),
            )
            schedule = cursor.fetchone()
            if not schedule or schedule["status"] not in ("Scheduled", "In Progress"):
                raise ValueError("Choose an active schedule without a collection record.")

            cursor.execute(
                "INSERT INTO collection_records (schedule_id, collected_at, actual_weight_kg, remarks) VALUES (%s, NOW(), %s, %s)",
                (schedule_id, weight, remarks),
            )
            cursor.execute(
                "UPDATE collection_schedules SET status='Completed' WHERE schedule_id=%s",
                (schedule_id,),
            )
            cursor.execute(
                "UPDATE collection_requests SET status='Collected' WHERE request_id=%s",
                (schedule["request_id"],),
            )
            cursor.execute(
                "UPDATE vehicles SET status='Available' WHERE vehicle_id=%s",
                (schedule["vehicle_id"],),
            )
            conn.commit()
            flash("Collection record saved. The vehicle is available again.", "success")
        except (Error, ValueError) as error:
            conn.rollback()
            flash(str(error) if isinstance(error, ValueError) else "Could not save the collection record.", "error")
        finally:
            cursor.close()
            conn.close()
        return redirect(url_for("collection_records.index"))

    schedules = fetch_all("""
        SELECT s.schedule_id, r.full_name, s.scheduled_at
        FROM collection_schedules s
        JOIN collection_requests q ON q.request_id = s.request_id
        JOIN residents r ON r.resident_id = q.resident_id
        WHERE s.status IN ('Scheduled', 'In Progress')
          AND NOT EXISTS (
              SELECT 1 FROM collection_records c WHERE c.schedule_id = s.schedule_id
          )
        ORDER BY s.scheduled_at
    """)
    records = fetch_all("""
        SELECT c.collection_id, c.collected_at, c.actual_weight_kg,
               r.full_name, c.remarks
        FROM collection_records c
        JOIN collection_schedules s ON s.schedule_id = c.schedule_id
        JOIN collection_requests q ON q.request_id = s.request_id
        JOIN residents r ON r.resident_id = q.resident_id
        ORDER BY c.collected_at DESC
    """)
    return render_template("collection_records.html", schedules=schedules, records=records)
