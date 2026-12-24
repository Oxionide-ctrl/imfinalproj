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
    return render_template("dashboard.html")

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

if __name__ == "__main__":
    app.run(debug=True)