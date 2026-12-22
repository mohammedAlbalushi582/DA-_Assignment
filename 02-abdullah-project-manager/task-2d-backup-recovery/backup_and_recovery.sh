# Task 2d: Data Pump commands (run from the operating system prompt)
# Replace <password> and <service_name> with your own values

# Step 2: export
expdp rihal_user/<password>@<service_name> \
  DIRECTORY=RIHAL_DP_DIR \
  TABLES=PM_PROJECTS,PM_MILESTONES \
  DUMPFILE=rihal_pm_backup_%U.dmp \
  LOGFILE=exp_rihal_pm.log \
  CONSISTENT=YES

# Step 4: restore
impdp rihal_user/<password>@<service_name> \
  DIRECTORY=RIHAL_DP_DIR \
  TABLES=PM_MILESTONES \
  DUMPFILE=rihal_pm_backup_01.dmp \
  LOGFILE=imp_rihal_milestones.log \
  TABLE_EXISTS_ACTION=REPLACE
