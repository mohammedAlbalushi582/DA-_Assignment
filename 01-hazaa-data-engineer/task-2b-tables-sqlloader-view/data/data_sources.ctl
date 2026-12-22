OPTIONS (SKIP=1)
LOAD DATA
INFILE 'data_sources.csv'
INTO TABLE data_sources
FIELDS TERMINATED BY ','
(source_id, source_name, source_type, server_ip)
