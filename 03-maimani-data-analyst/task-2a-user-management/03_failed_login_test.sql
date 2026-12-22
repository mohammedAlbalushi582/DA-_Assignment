-- Task 2a: test FAILED_LOGIN_ATTEMPTS 3 (three wrong passwords lock the account)
CONNECT data_analyst/wrong1@xe
CONNECT data_analyst/wrong2@xe
CONNECT data_analyst/wrong3@xe
-- This one fails with ORA-28000 (account is locked), even with the right password
CONNECT data_analyst/your_password@xe

-- Unlock the account again
CONNECT system/your_password@xe
ALTER USER data_analyst ACCOUNT UNLOCK;
