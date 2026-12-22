#!/bin/bash
# =====================================================================
# Task 2d - Logical backup and recovery with Oracle Data Pump (Rihal)
# Reference script only: the task says practical implementation is not
# required. Shows the commands from section 2d of the report, for the
# Oracle container used in Task 2 (database FREEPDB1, schema rihal_app).
# =====================================================================

# ---- Step 1: prepare a backup directory -----------------------------
docker exec oracle mkdir -p /opt/oracle/oradata/rihal_backup
# then, in SQL*Plus as SYSTEM (sqlplus system@//localhost:1521/FREEPDB1):
#   CREATE DIRECTORY rihal_backup_dir AS '/opt/oracle/oradata/rihal_backup';
#   GRANT READ, WRITE ON DIRECTORY rihal_backup_dir TO rihal_app;

# ---- Step 2: logical backup (export) --------------------------------
docker exec oracle expdp rihal_app/RihalApp2026@//localhost:1521/FREEPDB1 \
  DIRECTORY=rihal_backup_dir \
  DUMPFILE=rihal_tables.dmp \
  LOGFILE=exp_rihal_tables.log \
  TABLES=employees,client_projects

# copy the dump file off the database server
mkdir -p ~/RihalBackups
docker cp oracle:/opt/oracle/oradata/rihal_backup/rihal_tables.dmp ~/RihalBackups/

# ---- Step 3: accidental data loss (examples, in SQL*Plus as rihal_app)
#   DELETE FROM client_projects WHERE status = 'COMPLETED';
#   COMMIT;
# or
#   DROP TABLE client_projects;

# ---- Step 4: restore the affected table (import) --------------------
# table was dropped:
docker exec oracle impdp rihal_app/RihalApp2026@//localhost:1521/FREEPDB1 \
  DIRECTORY=rihal_backup_dir \
  DUMPFILE=rihal_tables.dmp \
  LOGFILE=imp_client_projects.log \
  TABLES=client_projects

# rows were deleted but the table still exists (use instead of the above):
# docker exec oracle impdp rihal_app/RihalApp2026@//localhost:1521/FREEPDB1 \
#   DIRECTORY=rihal_backup_dir DUMPFILE=rihal_tables.dmp \
#   LOGFILE=imp_client_projects.log TABLES=client_projects \
#   TABLE_EXISTS_ACTION=REPLACE

# ---- Step 5: verify (in SQL*Plus as rihal_app) ----------------------
#   SELECT COUNT(*) FROM client_projects;                -- 8 rows again
#   SELECT project_name, progress FROM v_project_overview;
#   SELECT constraint_name, constraint_type FROM user_constraints
#   WHERE  table_name = 'CLIENT_PROJECTS';
