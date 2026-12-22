-- Task 2b: a second user who can read only the view

-- as SYSTEM
CONNECT system/your_password@xe
CREATE ROLE da_report_role;
GRANT CREATE SESSION TO da_report_role;
CREATE USER da_reporter IDENTIFIED BY your_password DEFAULT TABLESPACE rihal_data TEMPORARY TABLESPACE temp PROFILE analyst_profile;
GRANT da_report_role TO da_reporter;

-- as DATA_ANALYST
CONNECT data_analyst/your_password@xe
GRANT SELECT ON v_da_project_performance TO da_report_role;

-- as DA_REPORTER (the view works, the base table is hidden: ORA-00942)
CONNECT da_reporter/your_password@xe
SELECT * FROM data_analyst.v_da_project_performance;
SELECT * FROM data_analyst.da_projects;
