@echo off
REM Database Backup Script for Windows
REM This script creates backups of both subscription and course databases

echo ======================================
echo EduNex Database Backup Script
echo ======================================
echo.

REM Create backup directory with timestamp
set BACKUP_DIR=database-backups
set TIMESTAMP=%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%
set TIMESTAMP=%TIMESTAMP: =0%
set BACKUP_PATH=%BACKUP_DIR%\%TIMESTAMP%

if not exist %BACKUP_DIR% mkdir %BACKUP_DIR%
mkdir %BACKUP_PATH%

echo Backup directory: %BACKUP_PATH%
echo.

REM Backup Subscription Database
echo [1/2] Backing up Subscription Database...
docker exec subscription-db-dev pg_dump -U subscription_user -d subscription_db --clean --if-exists --create > %BACKUP_PATH%\subscription_db_backup.sql
if %ERRORLEVEL% EQU 0 (
    echo ✓ Subscription database backed up successfully
) else (
    echo ✗ Failed to backup subscription database
    goto :error
)
echo.

REM Backup Course Database
echo [2/2] Backing up Course Database...
docker exec course-db-dev pg_dump -U postgress -d course_db --clean --if-exists --create > %BACKUP_PATH%\course_db_backup.sql
if %ERRORLEVEL% EQU 0 (
    echo ✓ Course database backed up successfully
) else (
    echo ✗ Failed to backup course database
    goto :error
)
echo.

REM Create a combined info file
echo Creating backup information file...
(
echo EduNex Database Backup
echo =====================
echo Backup Date: %date% %time%
echo.
echo Databases backed up:
echo - subscription_db ^(subscription-db-dev^)
echo - course_db ^(course-db-dev^)
echo.
echo Files:
echo - subscription_db_backup.sql
echo - course_db_backup.sql
echo.
echo To restore these backups on VM, use the restore-databases.sh script
) > %BACKUP_PATH%\README.txt

echo.
echo ======================================
echo Backup completed successfully!
echo ======================================
echo Location: %BACKUP_PATH%
echo.
echo Files created:
dir /b %BACKUP_PATH%
echo.
echo Next steps:
echo 1. Copy the entire folder '%BACKUP_PATH%' to your VM
echo 2. Run the restore-databases.sh script on the VM
echo.
pause
exit /b 0

:error
echo.
echo ======================================
echo Backup failed!
echo ======================================
echo Please ensure:
echo 1. Docker Desktop is running
echo 2. Database containers are running (subscription-db-dev and course-db-dev)
echo 3. Run: docker ps to verify containers are running
echo.
pause
exit /b 1
