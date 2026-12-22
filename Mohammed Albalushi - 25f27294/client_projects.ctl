OPTIONS (SKIP=1)
LOAD DATA
INFILE 'client_projects.csv'
BADFILE 'client_projects.bad'
APPEND
INTO TABLE client_projects
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  project_id,
  project_name,
  client,
  manager_id,
  start_date  DATE "YYYY-MM-DD",
  end_date    DATE "YYYY-MM-DD",
  budget_omr,
  status
)
