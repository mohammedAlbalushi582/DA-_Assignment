-- Task 2a: User management for the data analyst
-- Run as SYSTEM in SQL*Plus (Oracle 10g XE)

-- Enable resource limits
ALTER SYSTEM SET resource_limit = TRUE;
SHOW PARAMETER resource_limit

-- Profile
CREATE PROFILE analyst_profile LIMIT
  SESSIONS_PER_USER      2
  IDLE_TIME              15
  CONNECT_TIME           120
  FAILED_LOGIN_ATTEMPTS  3
  PASSWORD_LOCK_TIME     1
  PASSWORD_LIFE_TIME     60
  PASSWORD_GRACE_TIME    7
  PASSWORD_REUSE_MAX     5;

-- Role and privileges
CREATE ROLE analyst_role;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE TO analyst_role;

-- User
CREATE USER data_analyst IDENTIFIED BY your_password
  DEFAULT TABLESPACE rihal_data TEMPORARY TABLESPACE temp
  QUOTA 50M ON rihal_data PROFILE analyst_profile;

GRANT analyst_role TO data_analyst;
