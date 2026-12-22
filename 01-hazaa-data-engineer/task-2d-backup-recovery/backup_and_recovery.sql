-- Task 2d: logical backup and recovery with Data Pump
-- The folder C:\rihal_backup must exist before Step 1.

-- Step 1 (as SYSTEM): directory object
CREATE DIRECTORY dp_backup AS 'C:\rihal_backup';
GRANT READ, WRITE ON DIRECTORY dp_backup TO data_eng_user;

-- Step 3 (as data_eng_user): simulate an accident
DELETE FROM data_loads;
COMMIT;
SELECT COUNT(*) FROM data_loads;

-- Step 5 (as data_eng_user): check the result after the restore
SELECT COUNT(*) FROM data_loads;
SELECT * FROM load_view;
