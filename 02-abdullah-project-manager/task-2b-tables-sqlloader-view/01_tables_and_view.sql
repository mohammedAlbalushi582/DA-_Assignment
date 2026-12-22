-- Task 2b: tables and view (run as project_manager_user)

CREATE TABLE pm_projects (
  project_id   NUMBER PRIMARY KEY,
  project_name VARCHAR2(100),
  client_name  VARCHAR2(100),
  budget_omr   NUMBER(12,2),
  status       VARCHAR2(30)
);

CREATE TABLE pm_milestones (
  milestone_id   NUMBER PRIMARY KEY,
  project_id     NUMBER REFERENCES pm_projects(project_id),
  title          VARCHAR2(100),
  due_date       DATE,
  internal_notes VARCHAR2(200)
);

-- View that hides budget and internal notes
CREATE OR REPLACE VIEW pm_projects_overview_v AS
SELECT p.project_id,
       p.project_name,
       p.status,
       COUNT(m.milestone_id) AS total_milestones
FROM pm_projects p
LEFT JOIN pm_milestones m ON p.project_id = m.project_id
GROUP BY p.project_id, p.project_name, p.status;
