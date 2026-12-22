-- =====================================================================
-- Task 2b - Tables, SQL*Loader import and secure view (Rihal, Oracle 21c XE)
-- =====================================================================
SET LINESIZE 200
SET PAGESIZE 50

-- ---------------------------------------------------------------------
-- Part 1 (as SYSTEM):  sqlplus system@//localhost:1521/XEPDB1
-- ---------------------------------------------------------------------
GRANT CREATE VIEW TO rihal_app;

-- ---------------------------------------------------------------------
-- Part 2 (as the application owner):  sqlplus rihal_app/RihalApp2026@RIHALDB
-- ---------------------------------------------------------------------
CREATE TABLE employees (
  emp_id       NUMBER(5)     PRIMARY KEY,
  full_name    VARCHAR2(100) NOT NULL,
  email        VARCHAR2(100) UNIQUE,
  phone        VARCHAR2(15),
  national_id  VARCHAR2(10)  UNIQUE,
  department   VARCHAR2(50),
  job_title    VARCHAR2(60),
  hire_date    DATE,
  salary       NUMBER(8,2)   CHECK (salary > 0)
);

CREATE TABLE client_projects (
  project_id    NUMBER(5)     PRIMARY KEY,
  project_name  VARCHAR2(120) NOT NULL,
  client        VARCHAR2(120),
  manager_id    NUMBER(5)     REFERENCES employees(emp_id),
  start_date    DATE,
  end_date      DATE,
  budget_omr    NUMBER(12,2),
  status        VARCHAR2(20)  CHECK (status IN ('PLANNED','ACTIVE','COMPLETED','ON_HOLD'))
);

SELECT table_name, tablespace_name FROM user_tables
WHERE  table_name IN ('EMPLOYEES', 'CLIENT_PROJECTS');

-- ---------------------------------------------------------------------
-- Part 3: load the data with SQL*Loader (Command Prompt, NOT SQL*Plus)
--   cd C:\RihalTask2
--   sqlldr rihal_app/RihalApp2026@RIHALDB control=employees.ctl log=employees.log
--   sqlldr rihal_app/RihalApp2026@RIHALDB control=client_projects.ctl log=client_projects.log
-- ---------------------------------------------------------------------

-- Part 4: check the loaded rows (back in SQL*Plus as rihal_app)
COLUMN full_name    FORMAT a18
COLUMN email        FORMAT a24
COLUMN department   FORMAT a20
COLUMN job_title    FORMAT a25
COLUMN project_name FORMAT a28
COLUMN client       FORMAT a30

SELECT COUNT(*) AS employees_loaded FROM employees;
SELECT COUNT(*) AS projects_loaded  FROM client_projects;
SELECT emp_id, full_name, phone, national_id, department, hire_date, salary FROM employees ORDER BY emp_id;
SELECT project_id, project_name, client, manager_id, start_date, end_date, budget_omr, status
FROM   client_projects ORDER BY project_id;

-- ---------------------------------------------------------------------
-- Part 5: complex view that hides sensitive data
--   Hidden: salary, national_id, phone, email (employees) and budget_omr (projects)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_project_overview AS
SELECT p.project_id,
       p.project_name,
       p.client,
       e.full_name    AS project_manager,
       e.department   AS manager_department,
       p.start_date,
       p.end_date,
       CASE
         WHEN p.status = 'COMPLETED'                         THEN 'Completed'
         WHEN p.status = 'ACTIVE' AND p.end_date < SYSDATE   THEN 'Overdue'
         WHEN p.status = 'ACTIVE'                            THEN 'In progress'
         WHEN p.status = 'ON_HOLD'                           THEN 'On hold'
         ELSE 'Planned'
       END AS progress,
       ROUND(MONTHS_BETWEEN(p.end_date, p.start_date)) AS duration_months,
       (SELECT COUNT(*) FROM client_projects p2
        WHERE  p2.manager_id = p.manager_id)           AS manager_total_projects
FROM   client_projects p
JOIN   employees e ON e.emp_id = p.manager_id
WITH READ ONLY;

COLUMN project_manager    FORMAT a18
COLUMN manager_department FORMAT a20
COLUMN progress           FORMAT a12
SELECT project_name, client, project_manager, progress, duration_months, manager_total_projects
FROM   v_project_overview ORDER BY project_id;

-- the view is read-only: this fails with ORA-42399
UPDATE v_project_overview SET client = 'Test' WHERE project_id = 201;

-- give the analyst role (from Task 2a) access to the view only
GRANT SELECT ON v_project_overview TO rihal_analyst_role;

-- ---------------------------------------------------------------------
-- Part 6: test as the analyst:  sqlplus data_analyst/<password>@RIHALDB
--   SQL> SELECT project_name, project_manager, progress FROM rihal_app.v_project_overview;  -> works
--   SQL> SELECT full_name, salary FROM rihal_app.employees;   -> ORA-00942 (no access)
-- ---------------------------------------------------------------------
