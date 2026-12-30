#!/usr/bin/env bash
set -Eeuo pipefail

echo "Setting up..."

# ----- GLOBALS -----

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUPS_DIR="$SCRIPT_DIR/../backups"

ENV_FILE="$SCRIPT_DIR/../.env"

set -a
source "$ENV_FILE"
set +a

# 29-12-2026/20:19
STAMP="$(TZ=$TZ date '+%d-%m-%Y/%H-%M')"

# 29-12-2026-20:19
STAMP_FULL="$(TZ=$TZ date '+%d-%m-%Y-%H-%M')"

FILE_DIR="$BACKUPS_DIR/$STAMP"
FILE_EXT="sql"

DATABASES="acore_auth acore_characters acore_world"

# ----- INIT -----

cd "$SCRIPT_DIR"

# ----- START -----

echo "Start creating backups at: $STAMP_FULL"
echo "Path: $BACKUPS_DIR"

for database in $DATABASES; do 

    file_name="$database-$STAMP_FULL.$FILE_EXT"
    file_path="$FILE_DIR/$file_name"

    echo -e "\nStarted backup for $database"
    
    # Create folder
    mkdir -p "$FILE_DIR"

    # Create file path
    touch "$file_path"

    # Create backup
    docker compose exec -T "$DATABASE_NAME" mysqldump -h 127.0.0.1 -P"$DATABASE_CONTAINER_PORT" -u"$DATABASE_USER" -p"$DATABASE_PASSWORD" $database > "$file_path"

    echo "Completed !"
done

# ----- FINISH -----

echo -e "\n Backups created successfully !"
