import sqlite3
from pathlib import Path

from flask import Flask, jsonify, request

app = Flask(__name__)
DB_PATH = Path(__file__).resolve().parent / "rihal_pm.db"


def get_conn():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")
    return conn


def init_db():
    with get_conn() as conn:
        conn.executescript(
            """
            CREATE TABLE IF NOT EXISTS pm_projects (
                project_id   INTEGER PRIMARY KEY,
                project_name TEXT NOT NULL,
                client_name  TEXT NOT NULL,
                budget_omr   REAL,
                status       TEXT
            );

            CREATE TABLE IF NOT EXISTS pm_milestones (
                milestone_id   INTEGER PRIMARY KEY,
                project_id     INTEGER REFERENCES pm_projects(project_id),
                title          TEXT NOT NULL,
                due_date       TEXT,
                internal_notes TEXT
            );

            CREATE VIEW IF NOT EXISTS pm_projects_overview_v AS
            SELECT p.project_id,
                   p.project_name,
                   p.status,
                   COUNT(m.milestone_id) AS total_milestones
            FROM pm_projects p
            LEFT JOIN pm_milestones m ON p.project_id = m.project_id
            GROUP BY p.project_id, p.project_name, p.status;
            """
        )

        conn.executemany(
            "INSERT OR IGNORE INTO pm_projects VALUES (?,?,?,?,?)",
            [
                (1, "AI Portal", "Oman Logistics", 15000, "Active"),
                (2, "Cloud Migration", "Muscat Bank", 28000, "In Progress"),
                (3, "HR Automation", "Sohar Energy", 12000, "Completed"),
            ],
        )

        conn.executemany(
            "INSERT OR IGNORE INTO pm_milestones VALUES (?,?,?,?,?)",
            [
                (101, 1, "Design Phase", "2026-12-25", "Internal review pending"),
                (102, 1, "Testing Phase", "2027-01-10", "QA team assigned"),
                (103, 2, "Setup Servers", "2026-12-28", "Budget tight"),
                (104, 3, "Final Handover", "2026-12-15", "Client approved"),
            ],
        )


@app.route("/projects")
def projects():
    with get_conn() as conn:
        rows = conn.execute("SELECT * FROM pm_projects").fetchall()
    return jsonify([dict(r) for r in rows])


@app.route("/overview")
def overview():
    with get_conn() as conn:
        rows = conn.execute(
            "SELECT project_id, project_name, status, total_milestones "
            "FROM pm_projects_overview_v"
        ).fetchall()
    return jsonify([dict(r) for r in rows])


@app.route("/projects/<int:project_id>/milestones")
def project_milestones(project_id):
    with get_conn() as conn:
        rows = conn.execute(
            "SELECT milestone_id, project_id, title, due_date "
            "FROM pm_milestones WHERE project_id = ? ORDER BY milestone_id",
            (project_id,),
        ).fetchall()
    return jsonify([dict(r) for r in rows])


@app.route("/milestones", methods=["POST"])
def add_milestone():
    data = request.get_json(silent=True) or {}
    if not all(k in data for k in ("milestone_id", "project_id", "title", "due_date")):
        return jsonify({"error": "Missing required fields"}), 400
    with get_conn() as conn:
        try:
            conn.execute(
                "INSERT INTO pm_milestones VALUES (?,?,?,?,?)",
                (
                    data["milestone_id"],
                    data["project_id"],
                    data["title"],
                    data["due_date"],
                    data.get("internal_notes", ""),
                ),
            )
        except sqlite3.IntegrityError as exc:
            return jsonify({"error": str(exc)}), 400
    return jsonify({"status": "created", "milestone_id": data["milestone_id"]}), 201


if __name__ == "__main__":
    init_db()
    app.run(host="127.0.0.1", port=5000, debug=True)
