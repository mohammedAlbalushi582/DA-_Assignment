OPTIONS (SKIP=1, ERRORS=10)
LOAD DATA
INFILE 'da_projects.csv'
BADFILE 'da_projects.bad'
DISCARDFILE 'da_projects.dsc'
APPEND
INTO TABLE da_projects
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(project_id, project_name, client_name, sector,
 start_date DATE "YYYY-MM-DD", end_date DATE "YYYY-MM-DD",
 budget_omr, margin_pct, status, manager_name)
