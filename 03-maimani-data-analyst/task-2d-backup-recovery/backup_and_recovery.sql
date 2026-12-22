-- Task 2d: logical backup and recovery (Oracle 10g XE)
SET LINESIZE 200 PAGESIZE 50
SET DEFINE OFF

-- Step 1 (as SYSTEM): directory object. The folder C:\rihal_backup must exist.
CONNECT system/your_password@xe
CREATE DIRECTORY da_bkp AS 'C:\rihal_backup';
GRANT READ, WRITE ON DIRECTORY da_bkp TO data_analyst;

-- Step 2: export with Data Pump
HOST expdp data_analyst/your_password@xe TABLES=da_projects,da_metrics DIRECTORY=da_bkp DUMPFILE=da_tables.dmp LOGFILE=da_exp.log

-- Older alternative (exp), used in the report because of the SESSIONS_PER_USER limit
HOST exp data_analyst/your_password@xe FILE=C:\rihal_backup\da.dmp TABLES=(da_projects,da_metrics) LOG=C:\rihal_backup\da_exp.log

-- Step 3: simulate an accidental data loss
CONNECT data_analyst/your_password@xe
SHOW USER
SELECT COUNT(*) FROM da_metrics;
DELETE FROM da_metrics WHERE report_month < TO_DATE('2026-02-01','YYYY-MM-DD');
COMMIT;
SELECT COUNT(*) FROM da_metrics;

-- Step 4: restore only da_metrics
HOST impdp data_analyst/your_password@xe TABLES=da_metrics DIRECTORY=da_bkp DUMPFILE=da_tables.dmp LOGFILE=da_imp.log TABLE_EXISTS_ACTION=TRUNCATE

-- Step 5: check the result
SELECT COUNT(*) FROM da_metrics;
SELECT * FROM v_da_project_performance ORDER BY project_id;
