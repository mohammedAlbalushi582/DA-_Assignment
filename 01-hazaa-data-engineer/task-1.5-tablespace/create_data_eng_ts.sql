-- Task 1.5 (individual tablespace for the data engineer user)
-- Run as SYSTEM in SQL*Plus (Oracle 10g XE)
CREATE TABLESPACE data_eng_ts
  DATAFILE 'C:\ORACLEXE\ORADATA\XE\data_eng_ts01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 200M;
