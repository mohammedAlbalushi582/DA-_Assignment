-- Task 2b: tables (run as data_analyst)
CONNECT data_analyst/your_password@xe

CREATE TABLE da_projects (
  project_id   NUMBER(5) CONSTRAINT pk_da_proj PRIMARY KEY,
  project_name VARCHAR2(80) NOT NULL,
  client_name  VARCHAR2(60) NOT NULL,
  sector       VARCHAR2(30) NOT NULL,
  start_date   DATE NOT NULL,
  end_date     DATE,
  budget_omr   NUMBER(12,2) NOT NULL,
  margin_pct   NUMBER(5,2),
  status       VARCHAR2(15) NOT NULL
               CONSTRAINT ck_da_status CHECK (status IN ('PLANNED','ACTIVE','COMPLETED','ON HOLD')),
  manager_name VARCHAR2(60)
) TABLESPACE rihal_data;

CREATE TABLE da_metrics (
  metric_id          NUMBER(6) CONSTRAINT pk_da_metric PRIMARY KEY,
  project_id         NUMBER(5) NOT NULL CONSTRAINT fk_da_metric_proj REFERENCES da_projects(project_id),
  report_month       DATE NOT NULL,
  hours_logged       NUMBER(7,1) NOT NULL,
  tasks_completed    NUMBER(5) NOT NULL,
  defects_found      NUMBER(5) NOT NULL,
  satisfaction_score NUMBER(2,1) CONSTRAINT ck_da_score CHECK (satisfaction_score BETWEEN 1 AND 5),
  cost_omr           NUMBER(10,2) NOT NULL
) TABLESPACE rihal_data;

DESC da_projects
DESC da_metrics
