LOAD DATA
INFILE 'C:\rihal_load\milestones.csv'
INTO TABLE pm_milestones
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(milestone_id, project_id, title, due_date DATE "YYYY-MM-DD", internal_notes)
