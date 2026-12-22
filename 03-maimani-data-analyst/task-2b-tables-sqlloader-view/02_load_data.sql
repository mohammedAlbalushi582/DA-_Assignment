-- Task 2b: load the CSV files with SQL*Loader (run in SQL*Plus)
-- Replace your_password with the password of data_analyst
SET DEFINE OFF
HOST cd /d C:\da_project\oracle && sqlldr userid=data_analyst/your_password@xe control=da_projects.ctl log=da_projects.log
HOST cd /d C:\da_project\oracle && sqlldr userid=data_analyst/your_password@xe control=da_metrics.ctl log=da_metrics.log
