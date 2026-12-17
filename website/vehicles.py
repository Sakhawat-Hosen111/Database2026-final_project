from flask import Blueprint, flash, redirect, render_template, request, url_for
from mysql.connector import Error
from db import execute, fetch_all, fetch_one

bp = Blueprint("vehicles", __name__, url_prefix="/vehicles")


# Add a vehicle or update its details and availability.
@bp.route("/", methods=["GET", "POST"])
def index():
    if request.method == "POST":
        vehicle_id = request.form.get("vehicle_id", "").strip()
        registration = request.form.get("registration_number", "").strip()
        vehicle_type = request.form.get("vehicle_type", "").strip()
        capacity = request.form.get("capacity_kg", "").strip()
        status = request.form.get("status", "Available")

        try:
            capacity = float(capacity)
            if not registration or not vehicle_type or capacity <= 0:
                raise ValueError
            if status not in ("Available", "In Use", "Maintenance"):
                raise ValueError

            if vehicle_id:
                execute(
                    "UPDATE vehicles SET registration_number=%s, vehicle_type=%s, capacity_kg=%s, status=%s WHERE vehicle_id=%s",
                    (registration, vehicle_type, capacity, status, vehicle_id),
                )
                flash("Vehicle updated.", "success")
            else:
                execute(
                    "INSERT INTO vehicles (registration_number, vehicle_type, capacity_kg, status) VALUES (%s, %s, %s, %s)",
                    (registration, vehicle_type, capacity, status),
                )
                flash("Vehicle added.", "success")
        except ValueError:
            flash("Enter valid vehicle details and a positive capacity.", "error")
        except Error:
            flash("Could not save vehicle. Check that the registration number is unique.", "error")
        return redirect(url_for("vehicles.index"))

    vehicles = fetch_all("SELECT * FROM vehicles ORDER BY vehicle_id")
    edit_id = request.args.get("edit", type=int)
    selected = fetch_one(
        "SELECT * FROM vehicles WHERE vehicle_id=%s", (edit_id,)
    ) if edit_id else None
    return render_template("vehicles.html", vehicles=vehicles, selected=selected)
