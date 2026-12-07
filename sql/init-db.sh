#!/bin/bash

set -euo pipefail

SQLCMD=/opt/mssql-tools18/bin/sqlcmd

export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"

run_sql() {
    "$SQLCMD" -S database,1433 -U sa -C -b "$@"
}

echo "Checking database initialization..."

EXISTS=$(run_sql -d master -h -1 -W -Q \
    "SET NOCOUNT ON;
     SELECT CASE WHEN DB_ID('CountryTrustTrails')
     IS NULL THEN 0 ELSE 1 END;" | tr -d '[:space:]')

if [ "$EXISTS" = "1" ]; then
    echo "Checking whether CountryTrustTrails is ready..."

    READY=0

    for ATTEMPT in {1..30}; do

        if run_sql -d CountryTrustTrails -l 5 -t 5 \
            -Q "SET NOCOUNT ON; SELECT 1;" \
            > /dev/null 2>&1; then

            READY=1
            break

        fi

        echo "Waiting for database recovery..."
        sleep 2

    done

    if [ "$READY" = "0" ]; then
        echo "Database unavailable. Existing data preserved."
        exit 1
    fi

    INITIALIZED=$(run_sql -d CountryTrustTrails -h -1 -W -Q \
        "SET NOCOUNT ON;
         SELECT COUNT(*) FROM sys.extended_properties
         WHERE class = 0
         AND name = 'CW2DockerInitialized';" | tr -d '[:space:]')

    if [ "$INITIALIZED" = "1" ]; then
        echo "Database already initialized. Existing data preserved."
        exit 0
    fi

    echo "Incomplete database initialization detected."
    echo "Existing database preserved for inspection."
    exit 1
fi

if [[ ! "$COMPOSE_DB_PASSWORD" =~ ^[A-Za-z0-9]{16,}$ ]]; then
    echo "Invalid database service password format."
    exit 1
fi

echo "Creating CountryTrustTrails database..."

run_sql -d master -Q "CREATE DATABASE CountryTrustTrails;"

# Execute existing coursework SQL scripts

for SCRIPT in \
    01_CreateSchema.sql \
    02_CreateProfile.sql \
    03_CreateRemainingTables.sql \
    07_CreateTrigger.sql \
    04_InsertSampleData.sql \
    05_CreateView.sql \
    06_CreateStoredProcedures.sql \
    09_ConfigureUserRoles.sql
do
    echo "Executing $SCRIPT..."
    run_sql -i "/scripts/$SCRIPT"
done

echo "Creating restricted service account..."

run_sql -d master -Q \
    "IF SUSER_ID('profile_service_user') IS NULL
     CREATE LOGIN [profile_service_user]
     WITH PASSWORD = '$COMPOSE_DB_PASSWORD';"

run_sql -d CountryTrustTrails -Q \
    "CREATE USER [profile_service_user]
     FOR LOGIN [profile_service_user];"

run_sql -i /scripts/10_ConfigureServicePermissions.sql

# Record successful initialization

run_sql -d CountryTrustTrails -Q \
    "EXEC sys.sp_addextendedproperty
     @name = N'CW2DockerInitialized',
     @value = N'1';"

echo "Database initialization completed successfully."
