REM Task 2b: load the milestones with SQL*Loader
REM Replace your_password with the password of project_manager_user
cd C:\rihal_load
sqlldr userid=project_manager_user/your_password@XE control=milestones.ctl log=milestones.log
