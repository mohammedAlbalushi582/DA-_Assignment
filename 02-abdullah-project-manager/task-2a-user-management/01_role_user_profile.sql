-- Task 2a: User management for the project manager
-- Run as SYSTEM

CREATE ROLE project_manager_role;

GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW TO project_manager_role;

ALTER SYSTEM SET resource_limit = TRUE;

CREATE PROFILE pm_profile LIMIT
  FAILED_LOGIN_ATTEMPTS 3
  PASSWORD_LIFE_TIME 90
  SESSIONS_PER_USER 2
  IDLE_TIME 30;

CREATE USER project_manager_user IDENTIFIED BY your_password
  DEFAULT TABLESPACE project_manager_ts
  TEMPORARY TABLESPACE temp
  QUOTA 50M ON project_manager_ts
  PROFILE pm_profile;

GRANT project_manager_role TO project_manager_user;

ALTER USER project_manager_user QUOTA 100M ON project_manager_ts;

GRANT CREATE SEQUENCE TO project_manager_role;
