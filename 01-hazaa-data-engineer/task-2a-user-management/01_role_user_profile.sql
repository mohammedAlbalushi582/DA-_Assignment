-- Task 2a: User management for the data engineer
-- Run as SYSTEM in SQL*Plus (Oracle 10g XE)

-- Part 1: role, user and grants
CREATE ROLE data_engineer_role;

GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW TO data_engineer_role;

CREATE USER data_eng_user IDENTIFIED BY your_password
  DEFAULT TABLESPACE data_eng_ts
  TEMPORARY TABLESPACE temp
  QUOTA 50M ON data_eng_ts;

GRANT data_engineer_role TO data_eng_user;

-- Part 2: profile (resource limit and password restriction)
ALTER SYSTEM SET resource_limit = TRUE;

CREATE PROFILE data_eng_profile LIMIT
  SESSIONS_PER_USER 2
  PASSWORD_LIFE_TIME 90;

ALTER USER data_eng_user PROFILE data_eng_profile;

-- Part 3: other user management commands
ALTER USER data_eng_user QUOTA 100M ON data_eng_ts;

ALTER USER data_eng_user ACCOUNT LOCK;

ALTER USER data_eng_user ACCOUNT UNLOCK;
