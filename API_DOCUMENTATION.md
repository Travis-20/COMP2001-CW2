# Country Trust Trails - API Documentation

## 1. API Overview

The ProfileService provides RESTful endpoints for
authentication, profile management and retrieval
of associated user information.

| Component | Description |
|---|---|
| Framework | FastAPI |
| Programming Language | Python |
| Data Format | JSON |
| API Version | 1.0.0 |
| Database | Microsoft SQL Server 2022 |
| Database Schema | CW2 |
| Authentication | HTTP Basic and JWT Bearer |
| Testing Tools | Swagger UI and Postman |

## 2. Base URLs

| Service | URL |
|---|---|
| Backend API | http://127.0.0.1:8000 |
| Frontend API Proxy | http://127.0.0.1:8080/api |
| Swagger UI | http://127.0.0.1:8000/docs |
| OpenAPI Specification | http://127.0.0.1:8000/openapi.json |

## 3. Authentication

The API supports HTTP Basic Authentication and JWT
Bearer Authentication.

User credentials are verified through the University
of Plymouth Authenticator.

### 3.1 HTTP Basic Authentication

Protected endpoints can be accessed using a valid
registered email address and password.

In Postman:

1. Open the Authorization tab.
2. Select Basic Auth.
3. Enter the registered email address as the username.
4. Enter the corresponding password.
5. Send the request.

Actual passwords must not be stored in public
repositories or exported API collections.

### 3.2 JWT Authentication

Send a POST request to /auth/login.

Example request:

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

Passwords, signing secrets and authentication tokens
must not be committed to public repositories.

## 4. Endpoint Summary

| Method | Endpoint | Authentication | Success Status |
|---|---|---|---|
| GET | / | Not required | 200 |
| GET | /health | Not required | 200 |
| POST | /auth/login | Valid credentials | 200 |
| GET | /auth/check | Required | 200 |
| GET | /profiles | Administrator | 200 |
| GET | /profiles/me | Required | 200 |
| GET | /profiles/{profile_id} | Owner or administrator | 200 |
| POST | /profiles | Required | 201 |
| PUT | /profiles/{profile_id} | Owner or administrator | 200 |
| DELETE | /profiles/{profile_id} | Owner or administrator | 200 |

## 5. System Endpoints

### 5.1 GET /

Returns basic information about the ProfileService.

Authentication is not required.

Expected status:

200 OK

### 5.2 GET /health

Checks database connectivity.

Authentication is not required.

Example successful response:

```json
{
    "status": "healthy",
    "database": "connected"
}
```

Returns HTTP 503 if database connectivity fails.

## 6. Authentication Endpoints

### 6.1 POST /auth/login

Verifies supplied credentials using the external
University Authenticator and generates a JWT token.

Possible responses:

- 200: Authentication successful
- 401: Invalid credentials
- 422: Invalid request body
- 503: Authentication service unavailable

### 6.2 GET /auth/check

Verifies the authentication information supplied
with the request.

Example successful response:

```json
{
    "authenticated": true,
    "email": "grace@plymouth.ac.uk"
}
```

Returns HTTP 401 when authentication is missing
or invalid.

## 7. Profile Management Endpoints

### 7.1 GET /profiles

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

### 7.2 GET /profiles/me

Retrieves the profile associated with the
authenticated email address.

The response includes:

- Personal profile information
- Account role
- Subscription information
- Activity statistics
- Saved trails

Returns HTTP 404 if the authenticated user does not
have an existing profile.

### 7.3 GET /profiles/{profile_id}

Retrieves an existing profile using its unique
profile ID.

Example request:

```http
GET /profiles/1
```

General users may retrieve their own profiles only.

Administrators may retrieve other registered profiles.

Example unauthorized response:

```json
{
    "detail": "Access denied."
}
```

Expected status:

403 Forbidden

### 7.4 POST /profiles

Creates a new profile for the authenticated user.

Example request:

```json
{
    "username": "Ada Lovelace Test"
}
```

The POST endpoint accepts only the username.

The email address is obtained from the authenticated
identity rather than the request body.

New profiles receive the GeneralUser role.

Location and preferred activity can be configured
after profile creation using the PUT endpoint.

Example successful response excerpt:

```json
{
    "ProfileID": 4,
    "Username": "Ada Lovelace Test",
    "Email": "ada@plymouth.ac.uk",
    "AccessRole": "GeneralUser"
}
```

The generated profile ID is illustrative and may vary.

Possible responses:

- 201: Profile created successfully
- 401: Authentication required
- 409: Profile or username already exists
- 422: Invalid request body
- 503: Database service unavailable

### 7.5 PUT /profiles/{profile_id}

Updates an existing authorized profile.

Example request:

```http
PUT /profiles/4
```

Request body:

```json
{
    "username": "Ada Lovelace Test Updated",
    "user_location": "London, UK",
    "preferred_activity_type": "Run"
}
```

The email address and access role cannot be modified
through this endpoint.

Example successful response excerpt:

```json
{
    "ProfileID": 4,
    "Username": "Ada Lovelace Test Updated",
    "Email": "ada@plymouth.ac.uk",
    "UserLocation": "London, UK",
    "PreferredActivityType": "Run",
    "AccessRole": "GeneralUser"
}
```

Possible responses:

- 200: Profile updated successfully
- 401: Authentication required
- 403: Access denied
- 404: Profile not found
- 409: Conflicting username
- 422: Invalid request body
- 503: Database service unavailable

### 7.6 DELETE /profiles/{profile_id}

Deletes an authorized profile and associated
dependent records through a stored procedure.

Example request:

```http
DELETE /profiles/4
```

Example successful response:

```json
{
    "message": "Profile deleted successfully.",
    "ProfileID": 4
}
```

Possible responses:

- 200: Profile deleted successfully
- 401: Authentication required
- 403: Access denied
- 404: Profile not found
- 503: Database service unavailable

Deletion is permanent.

Disposable profiles in an isolated testing environment
should be used when testing deletion.

The external University Authenticator account is not
deleted by this operation.

## 8. Input Validation

### Profile Creation

| Field | Validation |
|---|---|
| username | Required, 1-50 characters |
| email | Obtained from authenticated identity |
| AccessRole | Automatically assigned GeneralUser |

Only username is accepted in the POST request body.

### Profile Updating

| Field | Validation |
|---|---|
| username | Required, 1-50 characters |
| user_location | Maximum 100 characters or null |
| preferred_activity_type | Hike, Run, Bike or null |
| email | Cannot be changed through this endpoint |
| AccessRole | Cannot be changed through this endpoint |

Unexpected request fields are rejected.

Validation is performed using Pydantic schemas and
database constraints.

## 9. HTTP Status Codes

| Status | Meaning |
|---|---|
| 200 OK | Successful operation |
| 201 Created | Profile created successfully |
| 401 Unauthorized | Authentication missing or invalid |
| 403 Forbidden | Access denied |
| 404 Not Found | Profile not found |
| 409 Conflict | Duplicate or conflicting profile |
| 422 Unprocessable Entity | Request validation failed |
| 503 Service Unavailable | Required service unavailable |

## 10. Role-Based Access Control

| Operation | GeneralUser | Administrator |
|---|---|---|
| View own profile | Allowed | Allowed |
| View all profiles | Denied | Allowed |
| View another profile | Denied | Allowed |
| Update own profile | Allowed | Allowed |
| Update another profile | Denied | Allowed |
| Delete own profile through API | Allowed | Allowed |
| Delete another profile | Denied | Allowed |

Authenticated users without an existing profile
may create their own GeneralUser profile.

The administrator interface prevents accidental
self-deletion through its Delete button.

Backend authorization checks remain responsible
for enforcing ownership and access permissions.

## 11. Database Integration

The REST API uses the following stored procedures:

- CW2.sp_CreateProfile
- CW2.sp_ReadProfile
- CW2.sp_UpdateProfile
- CW2.sp_DeleteProfile

Profile summary information is obtained using:

CW2.vw_UserProfileSummary

The audit trigger records new profile additions.

The backend connects using a restricted database
service account.

## 12. Security Considerations

- External authentication service
- Signed and time-limited JWT tokens
- Backend ownership validation
- Backend role-based authorization
- Parameterised SQL queries
- Pydantic input validation
- Database constraints
- Restricted database permissions
- Environment-based secret management
- Restricted CORS configuration
- Generic error responses
- Safe rendering of frontend data

The application uses local HTTP for coursework
demonstration.

Production deployment should enforce HTTPS and
appropriate certificate verification.

## 13. Swagger API Testing

Open:

http://127.0.0.1:8000/docs

Swagger UI provides interactive endpoint testing,
request schemas and response documentation.

Use the Authorize button to supply the appropriate
authentication information before testing protected
endpoints.

## 14. Postman API Testing

Postman was used as an independent REST API testing
client.

The collection contains the following requests:

| Request | Method | Endpoint |
|---|---|---|
| 01 - Health Check | GET | /health |
| 02 - Read Profile | GET | /profiles/me |
| 03 - Unauthorized Profile Access | GET | /profiles/2 |
| 04 - Prepare Test Profile | DELETE | /profiles/3 |
| 05 - Create Profile | POST | /profiles |
| 06 - Update Profile | PUT | /profiles/{profile_id} |
| 07 - Delete Profile | DELETE | /profiles/{profile_id} |

After deleting the temporary profile, GET /profiles/me
was used to verify that the profile no longer existed.

The destructive CRUD tests were performed in an
isolated Docker Compose testing environment with
a separate database volume.

The original coursework database was preserved.

## 15. Defect Resolution

The initial POST request contained unsupported fields
and returned HTTP 422.

The corrected POST request contains only the username.

The frontend creation interface was subsequently
updated to match the actual backend request schema.

The corrected creation and deletion operations were
tested successfully.

## 16. Related Documentation

- README.md: Installation and deployment instructions
- TEST_CASES.md: Testing procedures and results
- Swagger UI: Interactive API documentation
- OpenAPI specification: Machine-readable API schema
