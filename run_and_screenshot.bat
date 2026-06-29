@echo off
title Oracle PDB Assignment - Screenshot Mode
setlocal enabledelayedexpansion

set BATCH_DIR=%~dp0
set ORAHOME=C:\Users\elZEB\Downloads\WINDOWS.X64_213000_db_home
set SQLPLUS="%ORAHOME%\bin\sqlplus.exe"

:check_oracle
if not exist %SQLPLUS% (
    cls
    echo ============================================================
    echo  ERROR: SQL*Plus not found at:
    echo  %ORAHOME%\bin\sqlplus.exe
    echo.
    echo  Check your Oracle installation path.
    echo ============================================================
    pause
    exit /b 1
)

cls
echo ============================================================
echo  Oracle PDB Assignment 2 - Screenshot Helper
echo  Student: Shmo ^| ID: 31363_2025
echo ============================================================
echo.
echo SQL*Plus: %SQLPLUS%
echo.
pause

cls
echo ============================================================
echo  TASK 1a: CREATE PDB
echo  Screenshot -^> screenshots\pdb_creation.png
echo ============================================================
%SQLPLUS% /nolog "@%BATCH_DIR%screenshots\task1a_create_pdb.sql"
echo.
pause

cls
echo ============================================================
echo  TASK 1b: OPEN PDB
echo  Screenshot -^> screenshots\pdb_open_status.png
echo ============================================================
%SQLPLUS% /nolog "@%BATCH_DIR%screenshots\task1b_open_pdb.sql"
echo.
pause

cls
echo ============================================================
echo  TASK 1c: USER CREATION
echo  Screenshot -^> screenshots\user_creation.png
echo ============================================================
%SQLPLUS% /nolog "@%BATCH_DIR%screenshots\task1c_user_creation.sql"
echo.
pause

cls
echo ============================================================
echo  TASK 1d: USER LOGIN
echo  Screenshot -^> screenshots\user_login.png
echo ============================================================
%SQLPLUS% /nolog "@%BATCH_DIR%screenshots\task1d_user_login.sql"
echo.
pause

cls
echo ============================================================
echo  TASK 2a: CREATE TEMPORARY PDB
echo  Screenshot -^> screenshots\temporary_pdb_creation.png
echo ============================================================
%SQLPLUS% /nolog "@%BATCH_DIR%screenshots\task2a_create_temp_pdb.sql"
echo.
pause

cls
echo ============================================================
echo  TASK 2b: DROP TEMP PDB
echo  Screenshot -^> screenshots\temporary_pdb_deletion.png
echo ============================================================
%SQLPLUS% /nolog "@%BATCH_DIR%screenshots\task2b_drop_temp_pdb.sql"
echo.
pause

cls
echo ============================================================
echo  TASK 3: OEM DASHBOARD
echo  Open https://localhost:5500/em, login as SYS
echo  Screenshot -^> screenshots\oem_dashboard.png
echo ============================================================
echo.
pause

cls
echo ============================================================
echo  ALL TASKS COMPLETE
echo ============================================================
echo.
echo 1. Rename .txt files in screenshots\ to .png backups
echo 2. Place your .png screenshots in screenshots\
echo 3. Review README.md and update if needed
echo.
pause
endlocal
