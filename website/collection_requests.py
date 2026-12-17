from flask import Blueprint, flash, redirect, render_template, request, url_for
from mysql.connector import Error
from db import execute, fetch_all

bp = Blueprint("collection_requests", __name__, url_prefix="/requests")


# Create a request for a resident and show all existing requests.
@bp.route("/", methods=["GET", "POST"])
def index():
    if request.method == "POST":
        resident_id = request.form.get("resident_id", type=int)
        category_id = request.form.get("category_id", type=int)
        address = request.form.get("pickup_address", "").strip()

        try:
            weight = float(request.form.get("estimated_weight_kg", "0"))
            if not resident_id or not category_id or not address or weight <= 0:
                raise ValueError
            execute(
                "INSERT INTO collection_requests (resident_id, category_id, request_date, pickup_address, estimated_weight_kg, status) VALUES (%s, %s, NOW(), %s, %s, 'Pending')",
                (resident_id, category_id, address, weight),
            )
            flash("Collection request created.", "success")
        except ValueError:
            flash("Choose a resident and category, and enter a positive weight.", "error")
        except Error:
            flash("Could not create the collection request.", "error")
        return redirect(url_for("collection_requests.index"))

    # Each request links one resident to one waste category through foreign keys.
    residents = fetch_all("SELECT resident_id, full_name FROM residents ORDER BY full_name")
    categories = fetch_all("SELECT category_id, category_name FROM waste_categories ORDER BY category_name")
    requests = fetch_all("""
        SELECT q.request_id, r.full_name, w.category_name, q.pickup_address,
               q.estimated_weight_kg, q.request_date, q.status
        FROM collection_requests q
        JOIN residents r ON r.resident_id = q.resident_id
        JOIN waste_categories w ON w.category_id = q.category_id
        ORDER BY q.request_id DESC
    """)
    return render_template(
        "collection_requests.html", residents=residents,
        categories=categories, requests=requests
    )
