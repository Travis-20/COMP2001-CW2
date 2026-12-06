import logging
from app.profiles import router as profile_router

import pyodbc
from fastapi import FastAPI, HTTPException, Depends
from app.auth import authenticate_user
from app.database import get_connection
from fastapi import Request, HTTPException
from fastapi.responses import JSONResponse
from fastapi.exceptions import RequestValidationError
from fastapi.exception_handlers import request_validation_exception_handler
from pydantic import BaseModel, ConfigDict, Field, SecretStr
from fastapi.middleware.cors import CORSMiddleware

from app.auth import create_access_token, verify_credentials

logger = logging.getLogger(__name__)

# Initialise the ProfileService application
app = FastAPI(
    title="Country Trust Trails ProfileService",
    description="""
## ProfileService Microservice

This RESTful microservice manages user profiles for
the Country Trust Trails application.

### Main Features

* Create, retrieve, update and delete user profiles.
* Retrieve user preferences and activity statistics.
* Display saved trails and subscription information.
* Authenticate users through the University Authenticator API.
* Enforce role-based access control.
* Maintain database integrity through SQL Server stored procedures.

### User Roles

* **General User:** Manage their own profile.
* **Administrator:** Manage user profiles across the system.

### Authentication

Protected endpoints require HTTP Basic Authentication.
Enter your registered email address and password using
the Authorize button.

### Technology Stack

* Python
* FastAPI
* Microsoft SQL Server
* PyODBC
* REST API
""",
    version="1.0.0",
    contact={
        "name": "COMP2001 ProfileService"
    },
    openapi_tags=[
        {
            "name": "System",
            "description": "Microservice status and health checks."
        },
        {
            "name": "Authentication",
            "description": "University Authenticator verification."
        },
        {
            "name": "Profiles",
            "description": "User profile CRUD operations and access control."
        }
    ]
)


# Allow communication with the frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://127.0.0.1:8080",
        "http://localhost:8080"
    ],
    allow_credentials=False,
    allow_methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type"]
)


# Root endpoint
@app.get(
    "/",
    tags=["System"],
    summary="Microservice information",
    description="Returns basic information about the Country Trust Trails ProfileService microservice."
)

def root():
   return {
    "service": "Country Trust Trails ProfileService",
    "version": "1.0.0",
    "status": "running"
}


# Database health check
@app.get(
    "/health",
    tags=["System"],
    summary="Check microservice health",
    description=(
        "Checks the operational status of the ProfileService "
        "microservice and its SQL Server database connection."
    ),
    responses={
        200: {"description": "Microservice and database are healthy"},
        503: {"description": "Database connection unavailable"}
    }
)


def health_check():
    connection = None

    try:
        connection = get_connection()
        cursor = connection.cursor()

        cursor.execute("SELECT 1")
        cursor.fetchone()

        return {
            "status": "healthy",
            "database": "connected"
        }

    except (pyodbc.Error, RuntimeError):
        logger.exception("Database health check failed.")

        raise HTTPException(
            status_code=503,
            detail="Database connection unavailable."
        )

    finally:
        if connection is not None:
            connection.close()


# Authentication verification endpoint
@app.get(
    "/auth/check",
    tags=["Authentication"],
    summary="Verify user authentication",
    description=(
        "Validates user credentials through the University "
        "Authenticator API and returns the authenticated email address."
    ),
    responses={
        200: {"description": "Authentication successful"},
        401: {"description": "Missing or invalid credentials"},
        503: {"description": "Authentication service unavailable"}
    }
)


def check_authentication(
    email: str = Depends(authenticate_user)
):
    return {
        "authenticated": True,
        "email": email
    }


# Login request validation
class LoginRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    email: str = Field(min_length=1, max_length=100)
    password: SecretStr = Field(min_length=1, max_length=1024)


# Prevent sensitive login data from appearing in validation errors
@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc):
    if request.url.path.rstrip("/") == "/auth/login":
        return JSONResponse(
            status_code=422,
            content={"detail": "Invalid login request."}
        )

    return await request_validation_exception_handler(
        request, exc
    )


# Authenticate a user and issue a JWT access token
@app.post(
    "/auth/login",
    tags=["Authentication"],
    summary="User login",
    description=(
        "Authenticates a user through the University "
        "Authenticator API and returns a signed JWT access token."
    ),
    responses={
        200: {"description": "Login successful"},
        401: {"description": "Invalid credentials"},
        422: {"description": "Invalid login request"},
        503: {"description": "Authentication service unavailable"}
    }
)
def login(data: LoginRequest):
    try:
        email = verify_credentials(
            data.email,
            data.password.get_secret_value()
        )

    except HTTPException as exc:
        if exc.status_code == 401:
            raise HTTPException(
                status_code=401,
                detail="Invalid email or password."
            )
        raise

    token = create_access_token(email)

    return JSONResponse(
        content={
            "message": "Login successful",
            "access_token": token,
            "token_type": "bearer",
            "email": email
        },
        headers={
            "Cache-Control": "no-store",
            "Pragma": "no-cache"
        }
    )

app.include_router(profile_router)