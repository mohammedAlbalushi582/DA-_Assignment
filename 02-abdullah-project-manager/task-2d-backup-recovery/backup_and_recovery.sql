-- Task 2d: logical backup and recovery with Data Pump
-- Names are as written in the report (user rihal_user, directory rihal_dp_dir)

-- Step 1 (as SYSTEM): directory object
CREATE OR REPLACE DIRECTORY rihal_dp_dir AS 'C:\rihal_dp';
GRANT READ, WRITE ON DIRECTORY rihal_dp_dir TO rihal_user;

-- Step 3: check the data after an accidental loss
SELECT COUNT(*) AS remaining_milestones FROM PM_MILESTONES;

-- Step 5: verify after the restore
SELECT milestone_id, project_id, title, due_date
FROM PM_MILESTONES
ORDER BY milestone_id;

SELECT project_id, project_name, status, total_milestones
FROM pm_projects_overview_v;
