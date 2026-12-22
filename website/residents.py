from flask import Blueprint, flash, redirect, render_template, request, url_for
from mysql.connector import Error
from db import execute, fetch_all, fetch_one

bp = Blueprint("residents", __name__, url_prefix="/residents") # add resident management


# Add a resident or update the selected resident.
@bp.route("/", methods=["GET", "POST"])
def index():
    if request.method == "POST":
        resident_id = request.form.get("resident_id", "").strip()
        name = request.form.get("full_name", "").strip()
        phone = request.form.get("phone", "").strip()
        email = request.form.get("email", "").strip() or None
        address = request.form.get("address", "").strip()

        if not name or not phone or not address:
            flash("Name, phone and address are required.", "error")
        else:
            try:
                if resident_id: #Update resident if resident_id is provided, otherwise add new resident
                    execute(
                        "UPDATE residents SET full_name=%s, phone=%s, email=%s, address=%s WHERE resident_id=%s",
                        (name, phone, email, address, resident_id),
                    )
                    flash("Resident updated.", "success")
                else:
                    execute( #add new resident
                        "INSERT INTO residents (full_name, phone, email, address) VALUES (%s, %s, %s, %s)",
                        (name, phone, email, address),
                    )
                    flash("Resident added.", "success")
            except Error:
                flash("Could not save resident. Check that the phone number is unique.", "error")
        return redirect(url_for("residents.index"))

    residents = fetch_all(
        "SELECT resident_id, full_name, phone, email, address FROM residents ORDER BY resident_id"
    )
    edit_id = request.args.get("edit", type=int)
    selected = fetch_one(
        "SELECT * FROM residents WHERE resident_id=%s", (edit_id,)
    ) if edit_id else None
    return render_template("residents.html", residents=residents, selected=selected)
