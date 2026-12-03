#!/bin/env bash

SOURCE_DIR="$(pwd)"

## TODO: Create a way to sync to/from .gitignore ?
#        List excludes ?

EXCLUDE_DIR_1="./Kernel-Hardened"
EXCLIDE_DIR_2="./kernel-fastheaders-2026"
EXCLUDE_DIR_3="./_Kernels"
EXCLUDE_DIR_4="./rpmbuild"

BACKUP_FILE="KMirrorTool-OLD.tgz"

# Run Backup
# tar --exclude='./folder' --exclude='./upload/folder2' -zcvf /backup/filename.tgz .
# The following line may be required if double quotes dont work.  
## tar --exclude='$EXCLUDE_DIR_1' --exclude='$EXCLUDES_DIR_2' --exclude='$EXCLUDE_DIR_3'  --exclude='$EXCLUDE_DIR_4' -zcvf $BACKUP_FILE .

# Attempt to fix SC2016.
tar --exclude="$EXCLUDE_DIR_1" \
    --exclude="$EXCLUDES_DIR_2" \
    --exclude="$EXCLUDE_DIR_3" \
    --exclude="$EXCLUDE_DIR_4" \
    -zcvf "$BACKUP_FILE" "$SOURCE_DIR"


