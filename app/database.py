import os
from pathlib import Path

import pyodbc
from dotenv import load_dotenv

# Load configuration from the project directory
load_dotenv(Path(__file__).resolve().parent.parent / ".env")


def escape_odbc_value(value):
    """Safely format an ODBC connection string value."""
    return "{" + value.replace("}", "}}") + "}"


def get_connection():
    """Establish a connection to SQL Server."""

    # Read database configuration
    server = os.getenv("DB_SERVER")
    database = os.getenv("DB_NAME")
    auth = os.getenv("DB_AUTH", "windows").strip().lower()
    encrypt = os.getenv("DB_ENCRYPT", "yes")
    trust_certificate = os.getenv(
        "DB_TRUST_SERVER_CERTIFICATE", "no"
    )

    if not server or not database:
        raise RuntimeError("Database configuration is missing.")

    # Detect the installed SQL Server ODBC driver
    available_drivers = pyodbc.drivers()

    if "ODBC Driver 18 for SQL Server" in available_drivers:
        driver = "ODBC Driver 18 for SQL Server"

    elif "ODBC Driver 17 for SQL Server" in available_drivers:
        driver = "ODBC Driver 17 for SQL Server"

    else:
        raise RuntimeError("SQL Server ODBC driver not found.")

    # Build the base connection string
    connection_string = (
        f"DRIVER={{{driver}}};"
        f"SERVER={escape_odbc_value(server)};"
        f"DATABASE={escape_odbc_value(database)};"
        f"Encrypt={encrypt};"
        f"TrustServerCertificate={trust_certificate};"
    )

    # Windows Authentication for local development
    if auth == "windows":
        connection_string += "Trusted_Connection=yes;"

    # SQL Server Authentication for Docker deployment
    elif auth == "sql":
        username = os.getenv("DB_USER")
        password = os.getenv("DB_PASSWORD")

        if not username or not password:
            raise RuntimeError(
                "Database credentials are missing."
            )

        connection_string += (
            f"UID={escape_odbc_value(username)};"
            f"PWD={escape_odbc_value(password)};"
        )

    else:
        raise RuntimeError("Unsupported authentication method.")

    return pyodbc.connect(connection_string, timeout=5)


# Test the database connection
if __name__ == "__main__":
    connection = get_connection()

    try:
        cursor = connection.cursor()

        cursor.execute("SELECT DB_NAME()")
        database_name = cursor.fetchone()[0]

        cursor.execute("SELECT COUNT(*) FROM CW2.Profile")
        total_profiles = cursor.fetchone()[0]

        print("Database connection successful!")
        print(f"Database: {database_name}")
        print("Schema: CW2")
        print(f"Total profiles: {total_profiles}")

    finally:
        connection.close()
