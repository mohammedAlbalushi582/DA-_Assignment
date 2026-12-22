-- Task 2c: SQLite database used by the Flask page
CREATE TABLE clients (
   client_id     INTEGER PRIMARY KEY,
   client_name   TEXT NOT NULL,
   sector        TEXT,
   contact_email TEXT,
   contract_omr  REAL
);

CREATE TABLE projects (
   project_id   INTEGER PRIMARY KEY,
   project_name TEXT NOT NULL,
   client_id    INTEGER REFERENCES clients(client_id),
   status       TEXT,
   start_date   TEXT
);

INSERT INTO clients VALUES
 (1,'Energy Client','Energy','it@energy-client.example',120000),
 (2,'Telecom Client','Telecom','data@telecom-client.example',95000),
 (3,'Government Client','Government','digital@gov-client.example',210000);

INSERT INTO projects VALUES
 (101,'Data Migration Platform',1,'In progress','2026-02-01'),
 (102,'Customer Data Cleaning',2,'Completed','2026-05-15'),
 (103,'Service Portal',3,'In progress','2026-09-01'),
 (104,'Process Automation Pilot',1,'Planned','2027-01-10');

-- View with a JOIN. It hides contact_email and contract_omr.
CREATE VIEW client_projects_view AS
SELECT c.client_name, c.sector, p.project_name, p.status
FROM clients c JOIN projects p ON c.client_id = p.client_id;
