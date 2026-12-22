OPTIONS (SKIP=1)
LOAD DATA
INFILE 'data_loads.csv'
INTO TABLE data_loads
FIELDS TERMINATED BY ','
(load_id, load_name, source_id, status)
