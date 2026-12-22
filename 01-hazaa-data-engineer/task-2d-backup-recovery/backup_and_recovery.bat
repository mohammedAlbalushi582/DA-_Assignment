REM Task 2d: run these two commands from the operating system prompt (not SQL*Plus)
REM Replace your_password with the password of data_eng_user

REM Step 2: export the two tables
expdp data_eng_user/your_password TABLES=data_sources,data_loads DIRECTORY=dp_backup DUMPFILE=rihal_data.dmp LOGFILE=rihal_data_exp.log

REM Step 4: restore only data_loads
impdp data_eng_user/your_password TABLES=data_loads DIRECTORY=dp_backup DUMPFILE=rihal_data.dmp LOGFILE=rihal_data_imp.log TABLE_EXISTS_ACTION=TRUNCATE
