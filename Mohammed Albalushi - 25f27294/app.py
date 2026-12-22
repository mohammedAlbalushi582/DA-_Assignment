"""
Task 2c - Rihal staff and projects (Flask + SQLite)

Creates two tables (employees, projects), inserts sample records,
creates a simple view that hides sensitive staff data, and shows the
results of SQL queries in the browser.

Run:   pip install flask
       python app.py
Open:  http://127.0.0.1:5050
"""
import sqlite3
from flask import Flask, render_template_string

DB_FILE = "rihal_task2c.db"
app = Flask(__name__)

SCHEMA = """
DROP VIEW  IF EXISTS v_staff_directory;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    emp_id       INTEGER PRIMARY KEY,
    full_name    TEXT    NOT NULL,
    email        TEXT    UNIQUE,
    phone        TEXT,
    national_id  TEXT    UNIQUE,
    department   TEXT,
    job_title    TEXT,
    salary       REAL    CHECK (salary > 0)
);

CREATE TABLE projects (
    project_id    INTEGER PRIMARY KEY,
    project_name  TEXT NOT NULL,
    client        TEXT,
    manager_id    INTEGER REFERENCES employees(emp_id),
    status        TEXT CHECK (status IN ('PLANNED', 'ACTIVE', 'COMPLETED', 'ON_HOLD'))
);

-- Simple view: only the public staff directory, no salary, national ID or phone
CREATE VIEW v_staff_directory AS
SELECT emp_id, full_name, department, job_title, email
FROM   employees;
"""

EMPLOYEES = [
    (101, "Ahmed Al Harthy",  "ahmed.harthy@rihal.om",  "91234501", "10234567", "Project Management",   "Senior Project Manager", 2450),
    (102, "Fatma Al Rawahi",  "fatma.rawahi@rihal.om",  "92234502", "10345678", "Project Management",   "Project Manager",        1850),
    (103, "Salim Al Busaidi", "salim.busaidi@rihal.om", "93234503", "10456789", "Software Development", "Backend Developer",      1300),
    (104, "Maryam Al Lawati", "maryam.lawati@rihal.om", "94234504", "10567890", "Software Development", "Frontend Developer",     1150),
    (105, "Khalid Al Hinai",  "khalid.hinai@rihal.om",  "95234505", "10678901", "Data and AI",          "Data Engineer",          1700),
    (106, "Huda Al Kindi",    "huda.kindi@rihal.om",    "96234506", "10789012", "Data and AI",          "Data Analyst",           1050),
]

PROJECTS = [
    (201, "Student Records Portal",     "Ministry of Education",  101, "COMPLETED"),
    (202, "Clinic Appointment App",     "Ministry of Health",     102, "ACTIVE"),
    (203, "Work Permit e-Service",      "Ministry of Labour",     101, "ACTIVE"),
    (204, "Municipal Licensing Portal", "Muscat Municipality",    102, "COMPLETED"),
]

# The SQL queries shown on each page
QUERIES = {
    "employees": ("Employees table (all columns, including sensitive data)",
                  "SELECT * FROM employees ORDER BY emp_id;"),
    "projects":  ("Projects table",
                  "SELECT * FROM projects ORDER BY project_id;"),
    "view":      ("v_staff_directory view (sensitive columns excluded)",
                  "SELECT * FROM v_staff_directory ORDER BY emp_id;"),
}

PAGE = """
<!doctype html>
<html>
<head>
  <title>Rihal - Task 2c</title>
  <style>
    body  { font-family: Segoe UI, Arial, sans-serif; margin: 32px; color: #1f2937; }
    h1    { font-size: 22px; margin-bottom: 4px; }
    nav a { margin-right: 16px; color: #1f4e78; font-weight: 600; text-decoration: none; }
    nav a.active { text-decoration: underline; }
    pre   { background: #f3f4f6; padding: 10px 14px; border-left: 4px solid #1f4e78; }
    table { border-collapse: collapse; margin-top: 8px; }
    th, td { border: 1px solid #d1d5db; padding: 6px 12px; text-align: left; font-size: 14px; }
    th    { background: #1f4e78; color: white; }
    tr:nth-child(even) td { background: #f9fafb; }
    .note { color: #6b7280; font-size: 13px; }
  </style>
</head>
<body>
  <h1>Rihal &ndash; Staff and Projects (Flask + SQLite)</h1>
  <nav>
    {% for key, item in queries.items() %}
      <a href="/{{ key }}" class="{{ 'active' if key == current else '' }}">{{ item[0].split(' (')[0] }}</a>
    {% endfor %}
  </nav>
  <h2>{{ title }}</h2>
  <p class="note">SQL executed:</p>
  <pre>{{ sql }}</pre>
  <table>
    <tr>{% for c in columns %}<th>{{ c }}</th>{% endfor %}</tr>
    {% for row in rows %}
      <tr>{% for v in row %}<td>{{ v }}</td>{% endfor %}</tr>
    {% endfor %}
  </table>
  <p class="note">{{ rows|length }} row(s)</p>
</body>
</html>
"""


def init_db():
    """Create the tables and view, then insert the sample records."""
    con = sqlite3.connect(DB_FILE)
    con.executescript(SCHEMA)
    con.executemany("INSERT INTO employees VALUES (?, ?, ?, ?, ?, ?, ?, ?)", EMPLOYEES)
    con.executemany("INSERT INTO projects VALUES (?, ?, ?, ?, ?)", PROJECTS)
    con.commit()
    con.close()


def run_query(sql):
    con = sqlite3.connect(DB_FILE)
    cur = con.execute(sql)
    columns = [d[0] for d in cur.description]
    rows = cur.fetchall()
    con.close()
    return columns, rows


@app.route("/")
@app.route("/<page>")
def show(page="employees"):
    if page not in QUERIES:
        page = "employees"
    title, sql = QUERIES[page]
    columns, rows = run_query(sql)
    return render_template_string(PAGE, queries=QUERIES, current=page,
                                  title=title, sql=sql, columns=columns, rows=rows)


if __name__ == "__main__":
    init_db()
    # Also print the query results in the terminal
    for key, (title, sql) in QUERIES.items():
        columns, rows = run_query(sql)
        print(f"\n{title}\n{sql}")
        print(" | ".join(columns))
        for r in rows:
            print(" | ".join(str(v) for v in r))
    print("\nOpen http://127.0.0.1:5050 in your browser")
    # port 5050 (macOS uses port 5000 for AirPlay); host 0.0.0.0 also allows running it inside Docker
    app.run(host="0.0.0.0", port=5050, debug=False)
