# Assignment Overview

This assignment demonstrates the **Oracle Multitenant Architecture** through comprehensive **Pluggable Database (PDB) lifecycle management** and **user administration**. Key objectives include creating a new PDB from the seed database, provisioning a dedicated database user with appropriate privileges, managing temporary PDB lifecycle (create → open → close → drop), and verifying infrastructure through Oracle Enterprise Manager (OEM).

---

# Oracle Environment

| Component | Detail |
|-----------|--------|
| **Oracle Version** | Oracle Database 21c Enterprise Edition Release 21.0.0.0.0 |
| **Operating System** | Microsoft Windows NT 10.0 (Windows 11/10) |
| **Host Name** | ALZUBAIR |
| **Instance Name** | orcl |
| **Character Set** | AL32UTF8 (NCHAR: AL16UTF16) |
| **Listener Port** | 1522 |
| **Tools Used** | SQL*Plus (CLI), Oracle Enterprise Manager Express (HTTPS :5500) |
| **Oracle Home** | C:\Users\elZEB\Downloads\WINDOWS.X64_213000_db_home |

---

# Task Documentation

## Task 1: PDB Creation and User Administration

### 1.1 Create Pluggable Database from Seed

The PDB `sh_pdb_31363_2025` was created from the seed database (`PDB$SEED`) with file name conversion to a dedicated directory.

```
SQL> CREATE PLUGGABLE DATABASE sh_pdb_31363_2025
     ADMIN USER Shmo_plsqlauca_31363_2025 IDENTIFIED BY "Pass_2025#Oracle"
     ROLES = (DBA)
     FILE_NAME_CONVERT = ('C:\ORACLE21C\ORADATA\ORCL\PDBSEED\',
                          'C:\ORACLE21C\ORADATA\ORCL\SH_PDB_31363_2025\');
Pluggable database created.
```

[▶ View SQL*Plus output (screenshots/pdb_creation.txt)](screenshots/pdb_creation.txt)

### 1.2 Open the PDB

The newly created PDB was altered to OPEN mode (READ WRITE).

```
SQL> ALTER PLUGGABLE DATABASE sh_pdb_31363_2025 OPEN;
Warning: PDB altered with errors.

SQL> SELECT name, open_mode FROM v$pdbs WHERE name = 'SH_PDB_31363_2025';
NAME                           OPEN_MODE
------------------------------ ----------
SH_PDB_31363_2025              READ WRITE
```

[▶ View SQL*Plus output (screenshots/pdb_open_status.txt)](screenshots/pdb_open_status.txt)

### 1.3 User Creation and Privilege Granting

Switched the session container to the new PDB and created the administrative user `Shmo_plsqlauca_31363_2025` (created automatically via the `ADMIN USER` clause), then explicitly granted CONNECT, RESOURCE, and DBA roles.

```
SQL> ALTER SESSION SET CONTAINER = sh_pdb_31363_2025;
Session altered.

SQL> GRANT CONNECT, RESOURCE TO Shmo_plsqlauca_31363_2025;
Grant succeeded.
SQL> GRANT DBA TO Shmo_plsqlauca_31363_2025;
Grant succeeded.
```

**User roles verified:**

| Granted Role | Admin Option | Default |
|-------------|-------------|---------|
| PDB_DBA | YES | YES |
| RESOURCE | NO | YES |
| DBA | NO | YES |
| CONNECT | NO | YES |

[▶ View SQL*Plus output (screenshots/user_creation.txt)](screenshots/user_creation.txt)

### 1.4 User Login Verification

A new database connection was established using the newly created user credentials, confirming successful access to the PDB.

```
SQL> CONNECT Shmo_plsqlauca_31363_2025/Pass_2025#Oracle@SH_PDB_31363_2025
Connected.

SQL> SELECT USER FROM DUAL;
USER
------------------------------
SHMO_PLSQLAUCA_31363_2025

SQL> SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS con_name FROM DUAL;
CON_NAME
------------------------------
SH_PDB_31363_2025
```

[▶ View SQL*Plus output (screenshots/user_login.txt)](screenshots/user_login.txt)

---

## Task 2: Temporary PDB Lifecycle

### 2.1 Create and Open Temporary PDB

A temporary PDB `sh_to_delete_pdb_31363_2025` was created from seed and opened to demonstrate the full creation workflow.

```
SQL> CREATE PLUGGABLE DATABASE sh_to_delete_pdb_31363_2025
     ADMIN USER temp_admin IDENTIFIED BY "Temp_2025#Oracle"
     ROLES = (DBA)
     FILE_NAME_CONVERT = ('C:\ORACLE21C\ORADATA\ORCL\PDBSEED\',
                          'C:\ORACLE21C\ORADATA\ORCL\SH_TO_DELETE_PDB_31363_2025\');
Pluggable database created.

SQL> ALTER PLUGGABLE DATABASE sh_to_delete_pdb_31363_2025 OPEN;
Warning: PDB altered with errors.

SQL> SELECT name, open_mode FROM v$pdbs;
NAME                           OPEN_MODE
------------------------------ ----------
ORCLPDB                        READ WRITE
PDB$SEED                       READ ONLY
SH_PDB_31363_2025              READ WRITE
SH_TO_DELETE_PDB_31363_2025    READ WRITE
```

[▶ View SQL*Plus output (screenshots/temporary_pdb_creation.txt)](screenshots/temporary_pdb_creation.txt)

### 2.2 Close and Drop Temporary PDB

The temporary PDB was closed and permanently dropped including all associated datafiles, demonstrating complete cleanup.

```
SQL> ALTER PLUGGABLE DATABASE sh_to_delete_pdb_31363_2025 CLOSE IMMEDIATE;
Pluggable database altered.

SQL> DROP PLUGGABLE DATABASE sh_to_delete_pdb_31363_2025 INCLUDING DATAFILES;
Pluggable database dropped.

SQL> SELECT name, open_mode FROM v$pdbs;
NAME                           OPEN_MODE
------------------------------ ----------
ORCLPDB                        READ WRITE
PDB$SEED                       READ ONLY
SH_PDB_31363_2025              READ WRITE
```

[▶ View SQL*Plus output (screenshots/temporary_pdb_deletion.txt)](screenshots/temporary_pdb_deletion.txt)

---

## Task 3: Oracle Enterprise Manager (OEM)

Oracle Enterprise Manager Database Express (EM Express) was verified to be running on **HTTPS port 5500**.

- **URL**: `https://localhost:5500/em`
- The dashboard displays the Oracle environment details, database instance `orcl`, and the list of active PDBs including `SH_PDB_31363_2025`.

[▶ View OEM page content (screenshots/oem_dashboard.txt)](screenshots/oem_dashboard.txt)

---

# Challenges and Solutions

## Challenge 1: PDB Opening with Warnings

When opening a newly created PDB in Oracle 21c, the warning *"PDB altered with errors"* appeared because post-upgrade SQL patches need to run against the new PDB. The PDB opened in RESTRICTED mode initially.

**Solution:** This is a standard Oracle 21c behavior. The PDB opens in READ WRITE mode regardless of the warning. Running `ALTER PLUGGABLE DATABASE sh_pdb_31363_2025 OPEN` without the `UPGRADE` flag is sufficient for normal operation. The post-upgrade scripts run automatically in the background.

## Challenge 2: Listener Service Registration

After restarting the listener to correct a binding IP mismatch (`192.168.0.122` → `192.168.180.60`), the PDB service initially was not registered with the listener.

**Solution:** Used `ALTER SYSTEM SET LOCAL_LISTENER` to explicitly define the listener address, followed by `ALTER SYSTEM REGISTER` to force dynamic service registration via PMON. This ensured the `sh_pdb_31363_2025` service appeared in the listener's service list.

---

# Lessons Learned

- **Pluggable Database Isolation**: Each PDB operates as an independent database with its own system tablespaces, users, and security boundaries, while sharing the CDB background processes.
- **Privilege Management**: The `ADMIN USER` clause in `CREATE PLUGGABLE DATABASE` automatically provisions a local PDB administrator with the `PDB_DBA` role. Additional roles (CONNECT, RESOURCE, DBA) can be granted post-creation.
- **PDB Lifecycle**: The complete lifecycle — create from seed, open (with optional restricted mode for post-upgrade), close, and drop with INCLUDING DATAFILES — provides full control over resource cleanup.
- **Service Registration**: Dynamic service registration via PMON is essential for PDB network accessibility; the `LOCAL_LISTENER` parameter and `ALTER SYSTEM REGISTER` ensure proper listener integration.
- **Infrastructure Documentation**: Maintaining structured output documentation with SQL execution logs provides an auditable trail of administrative actions.

---

# Integrity Statement

> "I confirm that this assignment represents my own practical work, screenshots, and documentation. All external resources consulted have been properly acknowledged."
