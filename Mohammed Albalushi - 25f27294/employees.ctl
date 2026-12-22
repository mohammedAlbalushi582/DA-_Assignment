OPTIONS (SKIP=1)
LOAD DATA
INFILE 'employees.csv'
BADFILE 'employees.bad'
APPEND
INTO TABLE employees
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  emp_id,
  full_name,
  email,
  phone,
  national_id,
  department,
  job_title,
  hire_date   DATE "YYYY-MM-DD",
  salary
)
