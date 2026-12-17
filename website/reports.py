from flask import Blueprint, render_template
from db import fetch_all, fetch_one

bp = Blueprint("reports", __name__, url_prefix="/reports")


# Summarize collection and recycling results from the existing records.
@bp.get("/")
def index():
    summary = fetch_one("""
        SELECT
            (SELECT COUNT(*) FROM collection_requests) AS total_requests,
            (SELECT COUNT(*) FROM residents) AS total_residents,
            (SELECT COALESCE(SUM(actual_weight_kg), 0) FROM collection_records) AS collected_kg,
            (SELECT COALESCE(SUM(recycled_weight_kg), 0) FROM recycling_records) AS recycled_kg
    """)
    # LEFT JOIN keeps categories and centers visible even when they have no activity.
    categories = fetch_all("""
        SELECT w.category_name, COUNT(c.collection_id) AS collections,
               COALESCE(SUM(c.actual_weight_kg), 0) AS collected_kg
        FROM waste_categories w
        LEFT JOIN collection_requests q ON q.category_id = w.category_id
        LEFT JOIN collection_schedules s ON s.request_id = q.request_id
        LEFT JOIN collection_records c ON c.schedule_id = s.schedule_id
        GROUP BY w.category_id, w.category_name
        ORDER BY w.category_name
    """)
    centers = fetch_all("""
        SELECT rc.center_name, COUNT(rr.recycling_id) AS batches,
               COALESCE(SUM(rr.recycled_weight_kg), 0) AS recycled_kg
        FROM recycling_centers rc
        LEFT JOIN recycling_records rr ON rr.center_id = rc.center_id
        GROUP BY rc.center_id, rc.center_name
        ORDER BY rc.center_name
    """)
    return render_template("reports.html", summary=summary, categories=categories, centers=centers)
