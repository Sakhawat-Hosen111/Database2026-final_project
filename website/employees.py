from flask import Blueprint, flash, redirect, render_template, request, url_for
from mysql.connector import Error
from db import execute, fetch_all, fetch_one

bp = Blueprint("employees", __name__, url_prefix="/employees")


# Add an employee or update the selected employee.
@bp.route("/", methods=["GET", "POST"])
def index():
    if request.method == "POST":
        employee_id = request.form.get("employee_id", "").strip()
        name = request.form.get("full_name", "").strip()
        phone = request.form.get("phone", "").strip()
        role = request.form.get("job_role", "").strip()
        hire_date = request.form.get("hire_date", "").strip()

        if not all((name, phone, role, hire_date)):
            flash("All employee fields are required.", "error")
        else:
            try:
                if employee_id:
                    execute(
                        "UPDATE employees SET full_name=%s, phone=%s, job_role=%s, hire_date=%s WHERE employee_id=%s",
                        (name, phone, role, hire_date, employee_id),
                    )
                    flash("Employee updated.", "success")
                else:
                    execute(
                        "INSERT INTO employees (full_name, phone, job_role, hire_date) VALUES (%s, %s, %s, %s)",
                        (name, phone, role, hire_date),
                    )
                    flash("Employee added.", "success")
            except Error:
                flash("Could not save employee. Check that the phone number is unique.", "error")
        return redirect(url_for("employees.index"))

    employees = fetch_all("SELECT * FROM employees ORDER BY employee_id")
    edit_id = request.args.get("edit", type=int)
    selected = fetch_one(
        "SELECT * FROM employees WHERE employee_id=%s", (edit_id,)
    ) if edit_id else None
    return render_template("employees.html", employees=employees, selected=selected)
