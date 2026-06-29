CONNECT / AS SYSDBA
SET ECHO ON LINESIZE 200 PAGESIZE 100
PROMPT ===== TASK 1c: USER CREATION + PRIVILEGES =====
ALTER SESSION SET CONTAINER = sh_pdb_31363_2025;
PROMPT
PROMPT Grant standard privileges:
GRANT CONNECT, RESOURCE TO Shmo_plsqlauca_31363_2025;
GRANT DBA TO Shmo_plsqlauca_31363_2025;
PROMPT
PROMPT Verify user and roles:
COLUMN username FORMAT A35
COLUMN account_status FORMAT A20
COLUMN created FORMAT A15
SELECT username, account_status, created
FROM dba_users
WHERE username = 'SHMO_PLSQLAUCA_31363_2025';
PROMPT
COLUMN grantee FORMAT A30
COLUMN granted_role FORMAT A25
COLUMN admin FORMAT A10
COLUMN def FORMAT A10
SELECT grantee, granted_role, admin_option AS admin, default_role AS def
FROM dba_role_privs
WHERE grantee = 'SHMO_PLSQLAUCA_31363_2025';
EXIT
