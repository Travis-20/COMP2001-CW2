import os
from pathlib import Path
from datetime import datetime, timedelta, timezone

import jwt
import requests
from dotenv import load_dotenv
from fastapi import Depends, HTTPException
from fastapi.security import (
    HTTPBasic,
    HTTPBasicCredentials,
    HTTPBearer,
    HTTPAuthorizationCredentials
)

# Load environment configuration
load_dotenv(Path(__file__).resolve().parent.parent / ".env")

# Supported authentication methods
security = HTTPBasic(auto_error=False)
bearer_security = HTTPBearer(auto_error=False)

AUTH_API_URL = os.getenv("AUTH_API_URL")
JWT_SECRET_KEY = os.getenv("JWT_SECRET_KEY", "")
JWT_ALGORITHM = os.getenv("JWT_ALGORITHM", "HS256")
JWT_ISSUER = "countrytrust-profileservice"


# Validate JWT configuration
def get_jwt_settings():
    try:
        expiration = int(
            os.getenv("JWT_EXPIRATION_MINUTES", "30")
        )
    except ValueError:
        expiration = 0

    if (
        len(JWT_SECRET_KEY.encode("utf-8")) < 32
        or JWT_ALGORITHM != "HS256"
        or expiration <= 0
    ):
        raise HTTPException(
            status_code=503,
            detail="Token service unavailable."
        )

    return expiration


# Verify credentials using the University Authenticator
def verify_credentials(email: str, password: str):
    email = email.strip().lower()

    if not AUTH_API_URL or not AUTH_API_URL.startswith("https://"):
        raise HTTPException(
            status_code=503,
            detail="Authentication service unavailable."
        )

    try:
        response = requests.post(
            AUTH_API_URL,
            json={
                "email": email,
                "password": password
            },
            timeout=15,
            allow_redirects=False
        )

    except requests.RequestException:
        raise HTTPException(
            status_code=503,
            detail="Authentication service unavailable."
        )

    if response.status_code != 200:
        raise HTTPException(
            status_code=503,
            detail="Authentication service unavailable."
        )

    try:
        result = response.json()

    except ValueError:
        raise HTTPException(
            status_code=503,
            detail="Invalid authentication service response."
        )

    if result == ["Verified", "False"]:
        raise HTTPException(
            status_code=401,
            detail="Invalid email or password.",
            headers={"WWW-Authenticate": "Basic"}
        )

    if result != ["Verified", "True"]:
        raise HTTPException(
            status_code=503,
            detail="Unexpected authentication service response."
        )

    return email


# Generate a signed JWT access token
def create_access_token(email: str):
    expiration = get_jwt_settings()
    now = datetime.now(timezone.utc)

    payload = {
        "sub": email.strip().lower(),
        "iss": JWT_ISSUER,
        "iat": now,
        "exp": now + timedelta(minutes=expiration)
    }

    return jwt.encode(
        payload,
        JWT_SECRET_KEY,
        algorithm=JWT_ALGORITHM
    )


# Validate JWT signature and expiration
def verify_access_token(token: str):
    get_jwt_settings()

    try:
        payload = jwt.decode(
            token,
            JWT_SECRET_KEY,
            algorithms=["HS256"],
            issuer=JWT_ISSUER,
            options={
                "require": ["sub", "iss", "iat", "exp"]
            }
        )

        email = payload.get("sub")

        if not isinstance(email, str) or not email.strip():
            raise jwt.InvalidTokenError("Invalid subject")

        return email.strip().lower()

    except jwt.ExpiredSignatureError:
        raise HTTPException(
            status_code=401,
            detail="Access token has expired.",
            headers={"WWW-Authenticate": "Bearer"}
        )

    except jwt.InvalidTokenError:
        raise HTTPException(
            status_code=401,
            detail="Invalid access token.",
            headers={"WWW-Authenticate": "Bearer"}
        )


# Authenticate protected API requests
def authenticate_user(
    credentials: HTTPBasicCredentials = Depends(security),
    bearer: HTTPAuthorizationCredentials = Depends(bearer_security)
):
    # JWT authentication
    if bearer is not None:
        return verify_access_token(bearer.credentials)

    # Existing HTTP Basic Authentication
    if credentials is not None:
        return verify_credentials(
            credentials.username,
            credentials.password
        )

    raise HTTPException(
        status_code=401,
        detail="Not authenticated",
        headers={"WWW-Authenticate": "Basic, Bearer"}
    )
