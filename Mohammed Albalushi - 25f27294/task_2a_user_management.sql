-- =====================================================================
-- Task 2a - User Management (Rihal, Oracle Database 21c XE, XEPDB1)
-- Run as SYSTEM:  sqlplus system@//localhost:1521/XEPDB1
-- Run one block at a time and take a screenshot after each.
-- =====================================================================
SET LINESIZE 160
SET PAGESIZE 50
COLUMN grantee         FORMAT a20
COLUMN granted_role    FORMAT a22
COLUMN role            FORMAT a22
COLUMN privilege       FORMAT a20
COLUMN owner           FORMAT a12
COLUMN table_name      FORMAT a20
COLUMN resource_name   FORMAT a26
COLUMN limit           FORMAT a12
COLUMN username        FORMAT a15
COLUMN profile         FORMAT a24
COLUMN account_status  FORMAT a20

-- ---------------------------------------------------------------------
-- 2a.1  Create a role, give it privileges, create a user, grant the role
-- ---------------------------------------------------------------------
CREATE ROLE rihal_analyst_role;

GRANT CREATE SESSION TO rihal_analyst_role;
GRANT SELECT ON rihal_app.projects TO rihal_analyst_role;

CREATE USER data_analyst IDENTIFIED BY Analyst2026
  DEFAULT TABLESPACE users
  TEMPORARY TABLESPACE temp;

GRANT rihal_analyst_role TO data_analyst;

-- verify
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee = 'DATA_ANALYST';
SELECT grantee, privilege FROM dba_sys_privs WHERE grantee = 'RIHAL_ANALYST_ROLE';
SELECT grantee, owner, table_name, privilege FROM dba_tab_privs WHERE grantee = 'RIHAL_ANALYST_ROLE';

-- test (new Command Prompt):  sqlplus data_analyst/Analyst2026@RIHALDB
--   SQL> SELECT project_id, project_name, status FROM rihal_app.projects;

-- ---------------------------------------------------------------------
-- 2a.2  Profile with resource limits and password restrictions
-- ---------------------------------------------------------------------
SHOW PARAMETER resource_limit
-- If VALUE is FALSE, enable resource limits (TRUE is the default in 21c):
-- ALTER SYSTEM SET resource_limit = TRUE;

CREATE PROFILE rihal_analyst_profile LIMIT
  SESSIONS_PER_USER      2
  IDLE_TIME              30
  CONNECT_TIME           480
  FAILED_LOGIN_ATTEMPTS  3
  PASSWORD_LOCK_TIME     1/24
  PASSWORD_LIFE_TIME     90;

ALTER USER data_analyst PROFILE rihal_analyst_profile;

-- verify
SELECT resource_name, resource_type, limit FROM dba_profiles
WHERE  profile = 'RIHAL_ANALYST_PROFILE' AND limit <> 'DEFAULT'
ORDER  BY resource_type, resource_name;

SELECT username, profile, account_status FROM dba_users WHERE username = 'DATA_ANALYST';

-- test the resource limit first: open 3 Command Prompts and log in as data_analyst
--   in each; the third gets ORA-02391: exceeded simultaneous SESSIONS_PER_USER limit
--   (close them all afterwards)
-- then test the password restriction (in SQL*Plus):
--   SQL> CONNECT data_analyst/wrong1@RIHALDB      -> ORA-01017
--   SQL> CONNECT data_analyst/wrong2@RIHALDB      -> ORA-01017
--   SQL> CONNECT data_analyst/wrong3@RIHALDB      -> ORA-01017
--   SQL> CONNECT data_analyst/Analyst2026@RIHALDB -> ORA-28000: the account is locked

-- ---------------------------------------------------------------------
-- 2a.3  Additional user / role management commands (as SYSTEM)
-- ---------------------------------------------------------------------
-- Command 1: unlock the account locked by the failed logins
SELECT username, account_status FROM dba_users WHERE username = 'DATA_ANALYST';
ALTER USER data_analyst ACCOUNT UNLOCK;
SELECT username, account_status FROM dba_users WHERE username = 'DATA_ANALYST';

-- Command 2: revoke the direct table privilege from the role
REVOKE SELECT ON rihal_app.projects FROM rihal_analyst_role;
SELECT grantee, owner, table_name, privilege FROM dba_tab_privs WHERE grantee = 'RIHAL_ANALYST_ROLE';
-- test:  sqlplus data_analyst/Analyst2026@RIHALDB
--   SQL> SELECT * FROM rihal_app.projects;   -> ORA-00942: table or view does not exist

-- Command 3: force a password change at the next login
ALTER USER data_analyst PASSWORD EXPIRE;
SELECT username, account_status, expiry_date FROM dba_users WHERE username = 'DATA_ANALYST';
-- test:  sqlplus data_analyst/Analyst2026@RIHALDB
--   ORA-28001: the password has expired -> enter a new password, e.g. Analyst2027
