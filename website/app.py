from threading import Timer
import webbrowser

from flask import Flask, jsonify, render_template
from mysql.connector import Error

from db import fetch_one, fetch_dashboard_data
from secrets import token_hex
from residents import bp as residents_bp
from employees import bp as employees_bp
from vehicles import bp as vehicles_bp
from collection_requests import bp as collection_requests_bp
from scheduling import bp as scheduling_bp
from collection_records import bp as collection_records_bp
from recycling import bp as recycling_bp
from reports import bp as reports_bp

app = Flask(__name__) # create flask app
app.secret_key = token_hex(32)  # Local development key for form messages.

# Keep each management area in its own small module.
app.register_blueprint(residents_bp)
app.register_blueprint(employees_bp)
app.register_blueprint(vehicles_bp)
app.register_blueprint(collection_requests_bp)
app.register_blueprint(scheduling_bp)
app.register_blueprint(collection_records_bp)
app.register_blueprint(recycling_bp)
app.register_blueprint(reports_bp)


# Display the dashboard using live database information.
@app.get("/")
def index():
    try:
        dashboard = fetch_dashboard_data()

        return render_template(
            "index.html",
            dashboard=dashboard,
            total_requests=dashboard["total_requests"],
            database_status="Connected",
        )

    except (Error, RuntimeError):
        app.logger.exception("Dashboard database error")

        return render_template(
            "index.html",
            dashboard=None,
            total_requests=None,
            database_status="Unavailable",
        ), 503


# Provide dashboard data for frontend charts and tables.
@app.get("/api/dashboard")
def dashboard_api():
    try:
        return jsonify(
            status="ok",
            data=fetch_dashboard_data()
        )

    except (Error, RuntimeError):
        app.logger.exception("Dashboard API error")
        return jsonify(status="error"), 503


# Check whether the database connection is working.
@app.get("/api/health")
def health():
    try:
        result = fetch_one(
            "SELECT COUNT(*) AS total_requests "
            "FROM collection_requests"
        )

        return jsonify(status="ok", **result)

    except (Error, RuntimeError):
        app.logger.exception("Database connection failed")
        return jsonify(status="error"), 503


if __name__ == "__main__":
    url = "http://127.0.0.1:5000"

    Timer(
        1.0,
        lambda: webbrowser.open_new_tab(url)
    ).start()
# web run 
    app.run(
        host="127.0.0.1",
        port=5000,
        debug=False,
        use_reloader=False,
    )
