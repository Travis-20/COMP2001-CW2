# Country Trust Trails - API Documentation

## 1. API Overview

The ProfileService provides RESTful endpoints for
authentication, user profile management and the retrieval
of associated profile information.

Framework: FastAPI

Data format: JSON

API version: 1.0.0

Database: Microsoft SQL Server 2022

Database schema: CW2

## 2. Base URLs

| Service | URL |
|---|---|
| Backend API | http://127.0.0.1:8000 |
| Frontend API proxy | http://127.0.0.1:8080/api |
| Swagger UI | http://127.0.0.1:8000/docs |
| OpenAPI specification | http://127.0.0.1:8000/openapi.json |

## 3. Authentication

The API supports HTTP Basic Authentication and JWT
Bearer Authentication.

User credentials are verified through the University of
Plymouth Authenticator.

### JWT Authentication

Send a POST request to /auth/login.

Example request body:

```json
{
    "email": "grace@plymouth.ac.uk",
    "password": "<provided-password>"
}
```

Example successful response:

```json
{
    "message": "Login successful",
    "access_token": "<generated-jwt-token>",
    "token_type": "bearer",
    "email": "grace@plymouth.ac.uk"
}
```

Use the returned token in subsequent protected requests:

```http
Authorization: Bearer <generated-jwt-token>
```

JWT tokens expire after 30 minutes under the default
deployment configuration.

Actual passwords and authentication tokens must not
be stored in public repositories.

## 4. Endpoint Summary

| Method | Endpoint | Authentication | Success Status |
|---|---|---|---|
| GET | / | Not required | 200 |
| GET | /health | Not required | 200 |
| POST | /auth/login | Login credentials | 200 |
| GET | /auth/check | Required | 200 |
| GET | /profiles | Administrator | 200 |
| GET | /profiles/me | Required | 200 |
| GET | /profiles/{profile_id} | Owner or administrator | 200 |
| POST | /profiles | Required | 201 |
| PUT | /profiles/{profile_id} | Owner or administrator | 200 |
| DELETE | /profiles/{profile_id} | Owner or administrator | 200 |

## 5. System Endpoints

### GET /

Returns basic information about the ProfileService.

### GET /health

Checks database connectivity.

Example successful response:

```json
{
    "status": "healthy",
    "database": "connected"
}
```

Returns HTTP 503 if the database is unavailable.

## 6. Authentication Endpoints

### POST /auth/login

Verifies the supplied credentials using the external
University Authenticator and returns a JWT access token.

Possible responses:

- 200: Authentication successful
- 401: Invalid credentials
- 422: Invalid request body
- 503: Authentication service unavailable

### GET /auth/check

Verifies the authentication information supplied
with the request.

Example response:

```json
{
    "authenticated": true,
    "email": "grace@plymouth.ac.uk"
}
```

## 7. Profile Endpoints

### GET /profiles

Returns a list of registered user profiles.

Access is restricted to administrators.

Returned fields include:

- ProfileID
- Username
- Email
- UserLocation
- PreferredActivityType
- AccessRole

A general user attempting to access this endpoint
receives HTTP 403 Forbidden.

### GET /profiles/me

Retrieves the profile belonging to the authenticated
email address.

The response includes personal profile information,
subscription details, activity statistics and saved trails.

Returns HTTP 404 if the authenticated user does not
have an existing profile.

### GET /profiles/{profile_id}

Retrieves a profile using its unique profile ID.

Example:

GET /profiles/1

General users may retrieve their own profiles only.

Administrators may retrieve other existing profiles.

### POST /profiles

Creates a profile for the authenticated user.

Example request:

```json
{
    "username": "Example Test User",
    "user_location": "Devon, UK",
    "preferred_activity_type": "Hike"
}
```

The email address is obtained from the authenticated
identity rather than the request body.

New profiles receive the GeneralUser role.

A successful creation returns HTTP 201.

Duplicate profile information may return HTTP 409.

### PUT /profiles/{profile_id}

Updates an existing authorised profile.

Example:

PUT /profiles/1

Request body:

```json
{
    "username": "Grace Hopper",
    "user_location": "Plymouth, UK",
    "preferred_activity_type": "Hike"
}
```

The email address and access role cannot be modified
through this endpoint.

A successful update returns HTTP 200.

### DELETE /profiles/{profile_id}

Deletes an authorised profile and associated dependent
records through the database stored procedure.

Example response:

```json
{
    "message": "Profile deleted successfully.",
    "ProfileID": 4
}
```

The profile ID above is illustrative.

Deletion is permanent. Use only disposable test profiles
when testing this endpoint.

## 8. Input Validation

| Field | Validation |
|---|---|
| username | Required, 1-50 characters |
| user_location | Maximum 100 characters or null |
| preferred_activity_type | Hike, Run, Bike or null |
| email | Obtained from authenticated identity |
| AccessRole | Controlled by the application and database |

Unexpected fields in profile request bodies are rejected.

Validation is performed using Pydantic schemas and
database constraints.

## 9. HTTP Status Codes

| Status | Meaning |
|---|---|
| 200 | Successful request |
| 201 | Profile created |
| 401 | Authentication failed or token invalid |
| 403 | Access denied |
| 404 | Profile not found |
| 409 | Duplicate or conflicting profile information |
| 422 | Request validation failed |
| 503 | Required service unavailable |

## 10. Role-Based Access Control

| Operation | GeneralUser | Administrator |
|---|---|---|
| View own profile | Allowed | Allowed |
| View all profiles | Denied | Allowed |
| View another profile | Denied | Allowed |
| Create own profile | Allowed | Allowed if no profile exists |
| Update own profile | Allowed | Allowed |
| Update another profile | Denied | Allowed |
| Delete own profile through API | Allowed | Allowed |
| Delete another profile | Denied | Allowed |

The authenticated user must satisfy the applicable
backend authorisation checks.

The administrator interface prevents accidental
self-deletion through its Delete button.

## 11. Database Integration

The REST API uses the following stored procedures:

- CW2.sp_CreateProfile
- CW2.sp_ReadProfile
- CW2.sp_UpdateProfile
- CW2.sp_DeleteProfile

Profile summary information is obtained using:

CW2.vw_UserProfileSummary

The audit trigger records new profile additions.

## 12. Security Considerations

- External authentication service
- Signed and time-limited JWT tokens
- Backend ownership and role validation
- Parameterised SQL queries
- Input validation
- Restricted database service permissions
- Environment-based secret management
- Restricted CORS configuration
- Generic error responses

The deployment uses local HTTP for coursework
demonstration. Production deployment should enforce HTTPS.

## 13. Interactive API Testing

Open:

http://127.0.0.1:8000/docs

Swagger UI provides interactive endpoint testing,
request schemas and response documentation.

Use the Authorize button to supply the appropriate
authentication information before testing protected
endpoints.
