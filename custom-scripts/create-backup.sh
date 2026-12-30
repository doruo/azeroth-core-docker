#!/usr/bin/env bash
set -Eeuo pipefail

echo "Setting up..."

# ----- GLOBALS ---------------

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUPS_DIR="$SCRIPT_DIR/../backups"

# Import vars from .env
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

# ------------------------------

create_backup() {

    local database="$1"
    local file_path="$2"

    echo -e "\nStarted backup for $database"
    echo -e "Target path: $file_path"
        
    mkdir -p "$FILE_DIR" # Create folder
    touch "$file_path" # Create file

    # Create backup
    docker compose exec -T "$DATABASE_SERVICE_NAME" mysqldump -h 127.0.0.1 -P"$DATABASE_CONTAINER_PORT" -u"$DATABASE_USER" -p"$DATABASE_PASSWORD" $database > "$file_path"

    echo "Completed !"
}

create_backups() {

    cd "$SCRIPT_DIR" || return 1

    echo "Start creating backups at: $STAMP_FULL"
    echo "Path: $BACKUPS_DIR"

    local database
    local file_name
    local file_path
    
    for database in $DATABASES; do 
    
        file_name="$database-$STAMP_FULL.$FILE_EXT"
        file_path="$FILE_DIR/$file_name"

        create_backup "$database" "$file_path"
    done

    echo -e "\nBackups created successfully !"
}

main() {
    create_backups
}

main
