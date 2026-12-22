-- Task 1.5 (individual tablespace for the data analyst user)
-- Run as SYSTEM in SQL*Plus (Oracle 10g XE)
CONNECT system/your_password@xe

CREATE TABLESPACE rihal_data
  DATAFILE 'C:\oraclexe\oradata\XE\rihal_data01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

SELECT tablespace_name, status FROM dba_tablespaces WHERE tablespace_name='RIHAL_DATA';
