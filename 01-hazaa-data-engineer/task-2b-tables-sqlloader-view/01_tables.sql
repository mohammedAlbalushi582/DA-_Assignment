-- Task 2b: tables (run as data_eng_user)
-- CONNECT data_eng_user/your_password

CREATE TABLE data_sources (
  source_id   NUMBER PRIMARY KEY,
  source_name VARCHAR2(50),
  source_type VARCHAR2(20),
  server_ip   VARCHAR2(15)
);

CREATE TABLE data_loads (
  load_id   NUMBER PRIMARY KEY,
  load_name VARCHAR2(50),
  source_id NUMBER REFERENCES data_sources(source_id),
  status    VARCHAR2(20)
);
