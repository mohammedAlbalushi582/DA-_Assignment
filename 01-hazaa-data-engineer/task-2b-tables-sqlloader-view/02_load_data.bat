REM Task 2b: load the CSV files with SQL*Loader (run from the folder "data")
REM Replace your_password with the password of data_eng_user
cd data
sqlldr data_eng_user/your_password control=data_sources.ctl
sqlldr data_eng_user/your_password control=data_loads.ctl
