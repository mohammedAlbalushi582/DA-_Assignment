OPTIONS (SKIP=1, ERRORS=10)
LOAD DATA
INFILE 'da_metrics.csv'
BADFILE 'da_metrics.bad'
DISCARDFILE 'da_metrics.dsc'
APPEND
INTO TABLE da_metrics
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(metric_id, project_id, report_month DATE "YYYY-MM-DD",
 hours_logged, tasks_completed, defects_found, satisfaction_score, cost_omr)
