-- Task 2b: check the data and create the complex view (run as data_eng_user)
SELECT * FROM data_sources;
SELECT * FROM data_loads;

-- View with a JOIN. It hides the sensitive column server_ip.
CREATE VIEW load_view AS
SELECT s.source_name, s.source_type, l.load_name, l.status
FROM data_sources s
JOIN data_loads l ON s.source_id = l.source_id;

SELECT * FROM load_view;
