-- Task 2a: checks and other user management commands (run as SYSTEM)
SET LINESIZE 200
COLUMN username FORMAT A14
COLUMN profile FORMAT A16

SELECT username, profile, default_tablespace, account_status FROM dba_users WHERE username='DATA_ANALYST';
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee='DATA_ANALYST';
SELECT privilege FROM dba_sys_privs WHERE grantee='ANALYST_ROLE';
SELECT resource_name, limit FROM dba_profiles WHERE profile='ANALYST_PROFILE';

-- Quota, lock and unlock
ALTER USER data_analyst QUOTA 100M ON rihal_data;
ALTER USER data_analyst ACCOUNT LOCK;
SELECT username, account_status FROM dba_users WHERE username='DATA_ANALYST';
ALTER USER data_analyst ACCOUNT UNLOCK;
SELECT username, account_status FROM dba_users WHERE username='DATA_ANALYST';

-- Change the profile, revoke and grant a privilege
ALTER PROFILE analyst_profile LIMIT IDLE_TIME 10;
SELECT resource_name, limit FROM dba_profiles WHERE profile='ANALYST_PROFILE' AND resource_name='IDLE_TIME';
REVOKE CREATE SEQUENCE FROM analyst_role;
SELECT privilege FROM dba_sys_privs WHERE grantee='ANALYST_ROLE';
GRANT CREATE SEQUENCE TO analyst_role;
