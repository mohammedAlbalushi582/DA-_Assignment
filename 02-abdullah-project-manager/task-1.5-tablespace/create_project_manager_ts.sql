-- Task 1.5 (individual tablespace for the project manager user)
-- Run as SYSTEM in SQL*Plus (Oracle 10g XE)
CREATE TABLESPACE project_manager_ts
  DATAFILE 'C:\oraclexe\oradata\XE\project_manager_ts01.dbf'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 200M;
