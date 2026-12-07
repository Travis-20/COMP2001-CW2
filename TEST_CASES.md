# Country Trust Trails - Test Cases

## 1. Testing Overview

Testing was conducted to evaluate the functionality,
security, database integrity, usability, deployment
and reliability of the Country Trust Trails
ProfileService microservice.

Testing included database-level testing, REST API
testing, frontend testing and Docker integration
testing.

## 2. Test Environment

| Component | Environment |
|---|---|
| Operating System | Windows 11 |
| Development Environment | Visual Studio Code |
| Database | Microsoft SQL Server |
| Database Testing | SQL Server Management Studio |
| Backend | Python and FastAPI |
| API Testing | Swagger UI and Postman |
| Frontend Testing | Google Chrome |
| Containerisation | Docker Desktop |
| Orchestration | Docker Compose |
| Image Registry | Docker Hub |
| Version Control | Git and GitHub |

## 3. Database Testing

| ID | Test Case | Expected Result | Result |
|---|---|---|---|
| DB01 | Create CW2 schema | Schema created | Pass |
| DB02 | Create database tables | Tables created | Pass |
| DB03 | Insert demonstration records | Records inserted | Pass |
| DB04 | Retrieve profile summary view | Correct profile information | Pass |
| DB05 | Execute create stored procedure | New profile created | Pass |
| DB06 | Execute read stored procedure | Profile retrieved | Pass |
| DB07 | Execute update stored procedure | Profile updated | Pass |
| DB08 | Execute delete stored procedure | Profile removed | Pass |
| DB09 | Insert profile with audit trigger | Audit record generated | Pass |
| DB10 | Restricted database service account | Permitted operations succeed | Pass |

## 4. Authentication Testing

| ID | Test Case | Expected Result | Result |
|---|---|---|---|
| AU01 | Valid authentication credentials | HTTP 200 | Pass |
| AU02 | Invalid authentication credentials | HTTP 401 | Pass |
| AU03 | Successful JWT login | Access token returned | Pass |
| AU04 | Valid JWT access | Protected endpoint accessible | Pass |
| AU05 | Invalid JWT token | HTTP 401 | Pass |
| AU06 | Missing authentication | HTTP 401 | Pass |

## 5. Authorization Testing

| ID | Test Case | Expected Result | Result |
|---|---|---|---|
| AZ01 | General user retrieves own profile | HTTP 200 | Pass |
| AZ02 | General user retrieves another profile | HTTP 403 | Pass |
| AZ03 | Administrator lists profiles | HTTP 200 | Pass |
| AZ04 | General user lists all profiles | HTTP 403 | Pass |
| AZ05 | Member attempts administrator dashboard access | Redirect to member dashboard | Pass |
| AZ06 | Member attempts unauthorized profile editing | Access denied | Pass |
| AZ07 | Unauthenticated dashboard access | Redirect to login | Pass |

## 6. REST API Testing

| ID | Test Case | Expected Result | Result |
|---|---|---|---|
| API01 | GET / | Service information | Pass |
| API02 | GET /health | Healthy database connection | Pass |
| API03 | GET /auth/check | Authenticated identity returned | Pass |
| API04 | GET /profiles/me | Own profile returned | Pass |
| API05 | GET /profiles/{profile_id} | Authorized profile returned | Pass |
| API06 | PUT /profiles/{profile_id} | Profile updated | Pass |
| API07 | POST /profiles | HTTP 201 and new profile | Pass |
| API08 | DELETE /profiles/{profile_id} | HTTP 200 and profile removed | Pass |
| API09 | POST with unsupported fields | HTTP 422 | Pass |
| API10 | Retrieve deleted profile using /profiles/me | HTTP 404 | Pass |

Profile creation and deletion were verified using an
isolated Docker Compose testing environment.

## 7. Frontend Testing

| ID | Test Case | Expected Result | Result |
|---|---|---|---|
| FE01 | Open login interface | Interface displayed | Pass |
| FE02 | Login with valid credentials | Authentication succeeds | Pass |
| FE03 | Login with invalid credentials | Error message displayed | Pass |
| FE04 | General user login | Member dashboard displayed | Pass |
| FE05 | Administrator login | Administrator dashboard displayed | Pass |
| FE06 | Retrieve member information | Database values displayed | Pass |
| FE07 | Administrator searches profiles | Matching profiles displayed | Pass |
| FE08 | Administrator opens edit profile | Selected profile displayed | Pass |
| FE09 | Member updates profile | Success message displayed | Pass |
| FE10 | Logout | Session cleared and login displayed | Pass |
| FE11 | Mobile responsive layout | Layout adapts to mobile width | Pass |
| FE12 | Create profile for authenticated user without a profile | New profile created | Pass |
| FE13 | Administrator deletes disposable profile | Temporary profile removed | Pass |

Frontend creation and deletion tests were completed
against the temporary database rather than the original
coursework database.

## 8. Docker Deployment Testing

| ID | Test Case | Expected Result | Result |
|---|---|---|---|
| DK01 | Build backend Docker image | Image built successfully | Pass |
| DK02 | Build frontend Docker image | Image built successfully | Pass |
| DK03 | Start SQL Server container | Database healthy | Pass |
| DK04 | Automatic database initialization | Initializer exits with code 0 | Pass |
| DK05 | Start backend container | Backend healthy | Pass |
| DK06 | Start frontend container | Frontend running | Pass |
| DK07 | Access containerized frontend | Login page displayed | Pass |
| DK08 | Profile update inside Docker | Database record updated | Pass |
| DK09 | Recreate Docker Compose containers | Services restart successfully | Pass |
| DK10 | Verify database persistence | Updated record retained | Pass |
| DK11 | Publish backend image | Image available on Docker Hub | Pass |
| DK12 | Publish frontend image | Image available on Docker Hub | Pass |
| DK13 | Pull published Docker images | Pull completes successfully | Pass |
| DK14 | Deploy published images | Containers start successfully | Pass |
| DK15 | Create isolated testing environment | Separate database volume available | Pass |
| DK16 | Restore original deployment | Original profiles preserved | Pass |
| DK17 | Restart after database readiness correction | Services start successfully | Pass |

## 9. Postman Integration Testing

Postman was used to independently verify the REST API.

### Test PM01 - Health Check

Method: GET

Endpoint:

```text
http://127.0.0.1:8000/health
```

Authentication: None

Expected status: 200 OK

Expected response:

```json
{
    "status": "healthy",
    "database": "connected"
}
```

Result: Pass

### Test PM02 - Read Profile

Method: GET

Endpoint:

```text
http://127.0.0.1:8000/profiles/me
```

Authentication: Grace Hopper, Basic Auth

Expected status: 200 OK

Expected result: Grace's profile information,
activity statistics, subscription information
and saved trails are returned.

Result: Pass

Evidence: 117_Postman_ReadProfile.png

### Test PM03 - Unauthorized Profile Access

Method: GET

Endpoint:

```text
http://127.0.0.1:8000/profiles/2
```

Authentication: Grace Hopper, Basic Auth

Expected status: 403 Forbidden

Expected response:

```json
{
    "detail": "Access denied."
}
```

Result: Pass

Evidence: 118_Postman_UnauthorizedAccess.png

### Test PM04 - Prepare Disposable Profile

A separate Docker Compose project was created using
the project name comp2001-cw2-crudtest.

Ada's demonstration profile was removed from the
temporary database to allow her existing authenticated
identity to be used for the creation test.

Method: DELETE

Endpoint:

```text
http://127.0.0.1:8000/profiles/3
```

Authentication: Ada Lovelace, Basic Auth

Expected status: 200 OK

Result: Pass

### Test PM05 - Create Profile

Method: POST

Endpoint:

```text
http://127.0.0.1:8000/profiles
```

Authentication: Ada Lovelace, Basic Auth

Request body:

```json
{
    "username": "Ada Lovelace Test"
}
```

Expected status: 201 Created

Expected result: A new profile is created with a
generated profile ID and the GeneralUser role.

Result: Pass

Evidence: 119_Postman_CreateProfile.png

### Test PM06 - Update Profile

Method: PUT

Endpoint:

```text
http://127.0.0.1:8000/profiles/{profile_id}
```

Authentication: Ada Lovelace, Basic Auth

Request body:

```json
{
    "username": "Ada Lovelace Test Updated",
    "user_location": "London, UK",
    "preferred_activity_type": "Run"
}
```

The profile ID corresponds to the identifier
returned during the creation test.

Expected status: 200 OK

Expected result: Username, location and preferred
activity are updated.

Result: Pass

Evidence: 120_Postman_UpdateProfile.png

### Test PM07 - Delete Profile

Method: DELETE

Endpoint:

```text
http://127.0.0.1:8000/profiles/{profile_id}
```

Authentication: Ada Lovelace, Basic Auth

Expected status: 200 OK

Expected result: The disposable profile is removed.

Result: Pass

Evidence: 121_Postman_DeleteProfile.png

### Test PM08 - Verify Profile Deletion

Method: GET

Endpoint:

```text
http://127.0.0.1:8000/profiles/me
```

Authentication: Ada Lovelace, Basic Auth

Expected status: 404 Not Found

Expected result: The deleted profile cannot be retrieved.

Result: Pass

### Test PM09 - Invalid Creation Request

Method: POST

Endpoint:

```text
http://127.0.0.1:8000/profiles
```

Request body:

```json
{
    "username": "Ada Lovelace Test",
    "user_location": "London, UK",
    "preferred_activity_type": "Run"
}
```

Expected status: 422 Unprocessable Entity

Actual result: The unsupported fields were rejected.

Result: Pass for input validation.

The original intention of the request was to create a
profile successfully. However, the test identified an
incorrect request schema. The corrected request was
subsequently tested successfully.

## 10. Database Persistence Testing

### Objective

Verify that database records remain available after
Docker Compose containers are removed and recreated.

### Procedure

1. Sign in using the demonstration member account.
2. Open the profile management interface.
3. Change the location from Devon, UK to Plymouth, UK.
4. Save the profile.
5. Execute docker compose down.
6. Execute docker compose up -d.
7. Sign in again.
8. Verify that the updated location remains unchanged.
9. Restore the original demonstration value.

### Expected Result

The updated location remains available because SQL
Server uses a persistent named Docker volume.

### Result

Pass.

Evidence:

- 111_Docker_Persistence_Before.png
- 112_Docker_Persistence_After.png

## 11. Isolated CRUD Testing Environment

The original coursework deployment used the Compose
project name comp2001-cw2.

A separate temporary testing environment was created
using the project name comp2001-cw2-crudtest.

The original deployment was stopped before launching
the temporary deployment to avoid host port conflicts.

Separate database volumes were used:

```text
comp2001-cw2_sqlserver_data
comp2001-cw2-crudtest_sqlserver_data
```

This allowed profile creation, updating and deletion
to be tested without modifying the original
demonstration database.

The original coursework environment was restored
after the temporary tests.

The temporary environment was stopped.

## 12. Defects Identified and Resolved

### Defect 1 - Profile Creation Validation

Problem:

The initial POST request included location and preferred
activity fields that were not accepted by the profile
creation schema.

Observed result:

HTTP 422 Unprocessable Entity.

Resolution:

The frontend profile creation request was modified
to submit only the username.

The location and preferred activity fields were hidden
during profile creation.

These fields remain available during profile editing.

Files modified:

- frontend/js/profile.js
- API_DOCUMENTATION.md

Verification:

The corrected POST request and frontend creation
interface were successfully tested.

Status: Resolved.

### Defect 2 - Database Startup Timing

Problem:

The database initialization container failed when
restoring the original Docker environment.

Observed result:

SQL Server was responding, but the CountryTrustTrails
database could not be opened at that moment.

The initializer exited with code 1, preventing the
backend and frontend from starting.

Likely cause:

The SQL Server instance became available before the
existing application database completed recovery.

Resolution:

A retry mechanism was added to sql/init-db.sh.

The initialization script now attempts to connect to
the application database before checking its
initialization marker.

The retry mechanism preserves existing data and exits
with an error if the database remains unavailable.

Files modified:

- sql/init-db.sh

Verification:

The Docker Compose deployment was recreated and the
application started successfully.

Status: Resolved in the subsequent restart test.

## 13. Selected Screenshot Evidence

| Evidence File | Purpose |
|---|---|
| 99_Frontend_SuccessfulLogin.png | Successful authentication |
| 100_Frontend_UnsuccessfulLogin.png | Failed authentication |
| 101_Frontend_MemberDashboard.png | Member dashboard |
| 102_Frontend_AdministratorDashboard.png | Administrator dashboard |
| 103_Frontend_ProfileUpdate.png | Profile update |
| 104_Frontend_AdminSearch.png | Profile search |
| 105_Frontend_AdminEditProfile.png | Administrator profile editing |
| 106_Frontend_UnauthorizedAccess.png | Access restriction |
| 107_Frontend_MobileResponsive.png | Responsive layout |
| 108_Docker_FrontendImageBuild.png | Frontend image build |
| 109_Docker_ComposeDeployment.png | Container deployment |
| 110_Docker_MemberDashboard.png | Containerized member dashboard |
| 111_Docker_Persistence_Before.png | Record before recreation |
| 112_Docker_Persistence_After.png | Record after recreation |
| 113_DockerHub_PublishedImages.png | Published images |
| 114_DockerHub_SuccessfulPull.png | Successful Docker pull |
| 115_DockerHub_PublishedImageDeployment.png | Published image deployment |
| 116_GitHub_SourceCodeRepository.png | GitHub source code repository |
| 117_Postman_ReadProfile.png | Successful GET request |
| 118_Postman_UnauthorizedAccess.png | HTTP 403 response |
| 119_Postman_CreateProfile.png | Successful POST request |
| 120_Postman_UpdateProfile.png | Successful PUT request |
| 121_Postman_DeleteProfile.png | Successful DELETE request |
| 122_Frontend_CreateProfile.png | Frontend profile creation |
| 123_Frontend_DeleteProfile.png | Frontend profile deletion |

Screenshot files are maintained separately as coursework
evidence and are excluded from the public repository.

## 14. Further Testing Recommendations

Although the planned functional tests have been completed,
the following areas would benefit from further testing:

- Expired JWT tokens
- Authentication service interruptions
- Database service interruptions
- Concurrent profile updates
- Automated unit testing
- Automated integration testing
- Performance and load testing
- Database backup and recovery
- Production HTTPS configuration
- Audit log retention
- JWT revocation mechanisms

These recommendations represent future improvements
rather than completed test results.

## 15. Evaluation

The completed tests demonstrate that the ProfileService
supports authentication, role-based authorization,
profile creation, retrieval, updating and deletion.

Swagger UI and Postman were used to verify REST API
functionality.

Frontend testing demonstrated successful login,
profile management, administrator functionality,
access restrictions and responsive design.

Docker testing demonstrated containerized deployment,
database initialization and persistent storage.

The isolated testing environment enabled destructive
CRUD operations to be verified while preserving the
original demonstration database.

Integration testing identified profile creation
validation and database startup issues. Both were
addressed and subjected to subsequent testing.

The implementation provides a functional academic
microservice demonstration, with opportunities for
improved automated testing, production security,
backup and operational monitoring.
