from functools import wraps
import pymysql
from flask import Flask, render_template, request, redirect, url_for, session, flash
from werkzeug.security import generate_password_hash, check_password_hash

app = Flask(__name__)
app.secret_key = "hotel-secret-key"

def run_sql(sql, values=None):
    conn = pymysql.connect(host="localhost", user="root", password="",
                           database="Hotel Reservation and Front Desk",
                           cursorclass=pymysql.cursors.DictCursor)
    cursor = conn.cursor()
    cursor.execute(sql, values)
    rows = cursor.fetchall()
    conn.commit()
    conn.close()
    return rows

def login_required(view):
    @wraps(view)
    def wrapper(*args, **kwargs):
        if "user_id" not in session:
            flash("Please log in first.", "warning")
            return redirect(url_for("login"))
        return view(*args, **kwargs)
    return wrapper

def admin_required(view):
    @wraps(view)
    @login_required
    def wrapper(*args, **kwargs):
        if session["role"] != "admin":
            flash("Admin only.", "danger")
            return redirect(url_for("dashboard"))
        return view(*args, **kwargs)
    return wrapper

@app.route("/")
def index():
    return render_template("index.html")

@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        rows = run_sql("SELECT * FROM users WHERE username=%s AND is_active=1",
                       (request.form["username"],))
        if rows and check_password_hash(rows[0]["password_hash"], request.form["password"]):
            session["user_id"] = rows[0]["id"]
            session["name"] = rows[0]["full_name"]
            session["role"] = rows[0]["role"]
            return redirect(url_for("dashboard"))
        flash("Invalid username or password.", "danger")
    return render_template("login.html")

@app.route("/logout", methods=["POST"])
@login_required
def logout():
    session.clear()
    return redirect(url_for("login"))

@app.route("/dashboard")
@login_required
def dashboard():

    # 1. TOTAL RESERVATIONS
    total_reservations = run_sql(
        "SELECT COUNT(*) AS total FROM reservations"
    )[0]["total"]

    # 2. CURRENTLY CHECKED-IN RESERVATIONS
    checked_in = run_sql("""
        SELECT COUNT(*) AS total
        FROM reservations
        WHERE booking_status = 'Checked-in'
        AND check_in <= CURDATE()
        AND check_out > CURDATE()
    """)[0]["total"]

    # 3. AVAILABLE ROOMS
    available_rooms = run_sql("""
        SELECT COUNT(*) AS total
        FROM rooms
        WHERE room_status = 'Available'
    """)[0]["total"]

    # 4. TOTAL PAYMENT COLLECTION
    collected = run_sql("""
        SELECT COALESCE(SUM(amount), 0) AS total
        FROM payments
        WHERE payment_status IN ('Paid', 'Partial')
    """)[0]["total"]

    # 5. RESERVATIONS BY BOOKING STATUS
    reservation_rows = run_sql("""
        SELECT booking_status, COUNT(*) AS total
        FROM reservations
        GROUP BY booking_status
    """)

    reservation_statuses = [
        "Reserved", "Checked-in", "Checked-out", "Cancelled"
    ]

    reservation_counts = {
        row["booking_status"]: row["total"]
        for row in reservation_rows
    }

    # 6. OCCUPANCY BY ROOM TYPE
    occupancy_rows = run_sql("""
        SELECT
            rt.type_name,
            COUNT(DISTINCT CASE
                WHEN r.booking_status = 'Checked-in'
                AND r.check_in <= CURDATE()
                AND r.check_out > CURDATE()
                THEN rm.room_id
            END) AS occupied
        FROM room_types rt
        LEFT JOIN rooms rm ON rt.type_id = rm.type_id
        LEFT JOIN reservations r ON rm.room_id = r.room_id
        GROUP BY rt.type_id, rt.type_name
        ORDER BY rt.type_id
    """)

    # 7. PAYMENT COLLECTION OVER TIME
    payment_rows = run_sql("""
        SELECT
            payment_date,
            SUM(amount) AS total
        FROM payments
        WHERE payment_status IN ('Paid', 'Partial')
        GROUP BY payment_date
        ORDER BY payment_date
    """)

    # 8. ROOM AVAILABILITY
    availability_rows = run_sql("""
        SELECT room_status, COUNT(*) AS total
        FROM rooms
        GROUP BY room_status
    """)

    availability_statuses = [
        "Available", "Maintenance", "Inactive"
    ]

    availability_counts = {
        row["room_status"]: row["total"]
        for row in availability_rows
    }

    # CHART DATA
    chart_data = {
        "reservation_labels": reservation_statuses,
        "reservation_values": [
            reservation_counts.get(status, 0)
            for status in reservation_statuses
        ],

        "occupancy_labels": [
            row["type_name"] for row in occupancy_rows
        ],
        "occupancy_values": [
            row["occupied"] for row in occupancy_rows
        ],

        "payment_labels": [
            str(row["payment_date"])
            for row in payment_rows
        ],
        "payment_values": [
            float(row["total"]) for row in payment_rows
        ],

        "availability_labels": availability_statuses,
        "availability_values": [
            availability_counts.get(status, 0)
            for status in availability_statuses
        ]
    }

    return render_template(
        "dashboard.html",
        total_reservations=total_reservations,
        checked_in=checked_in,
        available_rooms=available_rooms,
        total_collected=float(collected),
        chart_data=chart_data
    )

@app.route("/users", methods=["GET", "POST"])
@app.route("/users/<int:user_id>", methods=["GET", "POST"])
@admin_required
def users(user_id=None):
    if request.method == "POST":
        username = request.form["username"].strip()
        full_name = request.form["full_name"].strip()
        password = request.form["password"]
        role = request.form["role"]
        same = run_sql("SELECT * FROM users WHERE username=%s", (username,))

        if username == "" or full_name == "" or (user_id is None and password == ""):
            flash("Please fill in all required fields.", "danger")
        elif same and same[0]["id"] != user_id:
            flash("Username already exists.", "danger")
        elif user_id == session["user_id"] and role != "admin":
            flash("You cannot remove your own admin role.", "danger")
        else:
            if user_id is None:
                run_sql("INSERT INTO users (username, password_hash, full_name, role) "
                        "VALUES (%s, %s, %s, %s)",
                        (username, generate_password_hash(password), full_name, role))
            else:
                run_sql("UPDATE users SET username=%s, full_name=%s, role=%s WHERE id=%s",
                        (username, full_name, role, user_id))
                if password != "":
                    run_sql("UPDATE users SET password_hash=%s WHERE id=%s",
                            (generate_password_hash(password), user_id))
            flash("User saved.", "success")
            return redirect(url_for("users"))

    rows = run_sql("SELECT * FROM users")
    edit = None
    if user_id:
        found = run_sql("SELECT * FROM users WHERE id=%s", (user_id,))
        if found:
            edit = found[0]
    return render_template("users.html", users=rows, edit=edit)

@app.route("/users/delete/<int:user_id>", methods=["POST"])
@admin_required
def delete_user(user_id):
    if user_id == session["user_id"]:
        flash("You cannot delete your own account.", "danger")
    else:
        run_sql("DELETE FROM users WHERE id=%s", (user_id,))
        flash("User deleted.", "success")
    return redirect(url_for("users"))

@app.route("/users/toggle/<int:user_id>", methods=["POST"])
@admin_required
def crud():
    
    return 
if __name__ == "__main__":
    app.run(debug=True)