#!/bin/bash
# Database Backup Script for Linux/Mac
# This script creates backups of both subscription and course databases

echo "======================================"
echo "EduNex Database Backup Script"
echo "======================================"
echo ""

# Create backup directory with timestamp
BACKUP_DIR="database-backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_PATH="$BACKUP_DIR/$TIMESTAMP"

mkdir -p "$BACKUP_PATH"

echo "Backup directory: $BACKUP_PATH"
echo ""

# Backup Subscription Database
echo "[1/2] Backing up Subscription Database..."
docker exec subscription-db-dev pg_dump -U subscription_user -d subscription_db --clean --if-exists --create > "$BACKUP_PATH/subscription_db_backup.sql"
if [ $? -eq 0 ]; then
    echo "✓ Subscription database backed up successfully"
else
    echo "✗ Failed to backup subscription database"
    exit 1
fi
echo ""

# Backup Course Database
echo "[2/2] Backing up Course Database..."
docker exec course-db-dev pg_dump -U postgress -d course_db --clean --if-exists --create > "$BACKUP_PATH/course_db_backup.sql"
if [ $? -eq 0 ]; then
    echo "✓ Course database backed up successfully"
else
    echo "✗ Failed to backup course database"
    exit 1
fi
echo ""

# Create a combined info file
echo "Creating backup information file..."
cat > "$BACKUP_PATH/README.txt" << EOF
EduNex Database Backup
=====================
Backup Date: $(date)

Databases backed up:
- subscription_db (subscription-db-dev)
- course_db (course-db-dev)

Files:
- subscription_db_backup.sql
- course_db_backup.sql

To restore these backups on VM, use the restore-databases.sh script
EOF

echo ""
echo "======================================"
echo "Backup completed successfully!"
echo "======================================"
echo "Location: $BACKUP_PATH"
echo ""
echo "Files created:"
ls -lh "$BACKUP_PATH"
echo ""
echo "Next steps:"
echo "1. Copy the entire folder '$BACKUP_PATH' to your VM"
echo "2. Run the restore-databases.sh script on the VM"
echo ""
