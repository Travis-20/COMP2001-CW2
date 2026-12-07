# Country Trust Trails - ProfileService

## 1. Project Overview

This project implements the ProfileService microservice for
the Country Trust Trails application as part of COMP2001
Information Management and Retrieval, Assessment 2 (CW2).

The microservice allows authenticated users to create, read,
update and delete profiles while addressing information
privacy, integrity, security and preservation.

## 2. Main Features

- University of Plymouth Authenticator integration
- HTTP Basic Authentication
- JWT Bearer Authentication
- Role-based access control
- Member dashboard
- Administrator dashboard
- Profile creation, retrieval, updating and deletion
- User profile search
- Activity statistics
- Saved trail information
- Subscription information
- RESTful API endpoints
- Interactive Swagger documentation
- SQL Server stored procedures and audit trigger
- Responsive frontend interface
- Docker Compose deployment
- Automatic database initialization
- Persistent database storage
- Database startup recovery mechanism

## 3. Technology Stack

| Component | Technology |
|---|---|
| Frontend | HTML, CSS and JavaScript |
| Web Server | Nginx |
| Backend | Python and FastAPI |
| Database | Microsoft SQL Server 2022 |
| Database Driver | PyODBC and ODBC Driver 18 |
| Authentication | University Authenticator and JWT |
| API Testing | Swagger UI and Postman |
| Database Testing | SQL Server Management Studio |
| Containerisation | Docker |
| Orchestration | Docker Compose |
| Image Registry | Docker Hub |
| Version Control | Git and GitHub |

## 4. System Architecture

```text
Web Browser
     |
Nginx Frontend
     |
FastAPI Backend
     |
Microsoft SQL Server
     |
Persistent Docker Volume
```

The backend communicates with the University of Plymouth
Authenticator to verify user credentials.

A temporary database initialization container creates the
database, CW2 schema, tables, demonstration data, views,
stored procedures, audit trigger and restricted database
service account.

The initialization process checks whether the database has
already been initialized to prevent duplicate demonstration
records.

A retry mechanism allows an existing database to finish
recovering before initialization checks are performed.

## 5. Project Structure

```text
COMP2001-CW2/
├── app/
│   ├── __init__.py
│   ├── auth.py
│   ├── database.py
│   ├── main.py
│   ├── profiles.py
│   └── schemas.py
├── frontend/
│   ├── css/
│   │   └── style.css
│   ├── js/
│   │   ├── login.js
│   │   ├── member.js
│   │   ├── admin.js
│   │   └── profile.js
│   ├── login.html
│   ├── member.html
│   ├── admin.html
│   ├── profile.html
│   ├── Dockerfile
│   └── nginx.conf
├── sql/
│   ├── 01_CreateSchema.sql
│   ├── 02_CreateProfile.sql
│   ├── 03_CreateRemainingTables.sql
│   ├── 04_InsertSampleData.sql
│   ├── 05_CreateView.sql
│   ├── 06_CreateStoredProcedures.sql
│   ├── 07_CreateTrigger.sql
│   ├── 08_TestDatabase.sql
│   ├── 09_ConfigureUserRoles.sql
│   ├── 10_ConfigureServicePermissions.sql
│   └── init-db.sh
├── diagrams/
├── .env.example
├── .gitignore
├── .dockerignore
├── Dockerfile
├── docker-compose.yml
├── requirements.txt
├── README.md
├── API_DOCUMENTATION.md
└── TEST_CASES.md
```

## 6. GitHub Repository

https://github.com/Travis-20/COMP2001-CW2

GitHub username: Travis-20

## 7. Docker Hub Images

### Backend

Repository:

https://hub.docker.com/r/cttprofileservice10/countrytrust-profileservice

Image:

```text
cttprofileservice10/countrytrust-profileservice:1.0
```

### Frontend

Repository:

https://hub.docker.com/r/cttprofileservice10/countrytrust-frontend

Image:

```text
cttprofileservice10/countrytrust-frontend:1.0
```

## 8. Installation and Deployment

### Prerequisites

- Docker Desktop or Docker Engine
- Docker Compose
- Git
- Python 3 for generating environment secrets
- Internet access
- Valid University Authenticator credentials
- Sufficient memory and storage for SQL Server

### Step 1: Clone the Repository

```bash
git clone https://github.com/Travis-20/COMP2001-CW2.git
cd COMP2001-CW2
```

### Step 2: Generate Environment Secrets

For a fresh installation without an existing .env file,
execute the following command in the project root:

```bash
python -c "from pathlib import Path; import secrets; Path('.env').open('x', encoding='utf-8').write('MSSQL_SA_PASSWORD=Aa1'+secrets.token_hex(24)+'\nCOMPOSE_DB_PASSWORD=Aa1'+secrets.token_hex(24)+'\nCOMPOSE_JWT_SECRET_KEY='+secrets.token_hex(32)+'\n')"
```

If Python is installed as python3, replace python with
python3.

This command generates:

- SQL Server administrator password
- Restricted database service password
- JWT signing secret

Do not overwrite an existing .env file belonging to an
initialized database.

Keep all environment secrets private.

### Step 3: Deploy Published Docker Images

```bash
docker compose up -d --no-build --pull always
```

Alternatively, build the application from source:

```bash
docker compose up -d --build
```

Ensure ports 8000 and 8080 are available before deployment.

### Step 4: Verify Container Status

```bash
docker compose ps -a
```

Expected results:

| Service | Expected Status |
|---|---|
| database | Healthy |
| db-init | Exited (0) |
| backend | Healthy |
| frontend | Running |

The db-init container exits after successful database
initialization. This is expected behaviour.

### Step 5: Access the Application

| Service | URL |
|---|---|
| Frontend | http://127.0.0.1:8080 |
| Backend | http://127.0.0.1:8000 |
| Swagger UI | http://127.0.0.1:8000/docs |
| OpenAPI specification | http://127.0.0.1:8000/openapi.json |
| Backend health | http://127.0.0.1:8000/health |
| Frontend proxy health | http://127.0.0.1:8080/api/health |

## 9. Demonstration Accounts

| Name | Email | Role |
|---|---|---|
| Grace Hopper | grace@plymouth.ac.uk | GeneralUser |
| Tim Berners-Lee | tim@plymouth.ac.uk | Administrator |
| Ada Lovelace | ada@plymouth.ac.uk | GeneralUser |

Use the corresponding credentials supplied by the
University Authenticator.

Passwords are intentionally excluded from this repository.

## 10. User Roles

### GeneralUser

- View own profile
- Update own profile
- View activity statistics
- View saved trails
- View subscription information
- Delete own profile through the authorized REST API

### Administrator

- View registered profiles
- Search user profiles
- View another user's profile
- Update user profiles
- Delete user profiles
- Manage own profile

### Authenticated User Without a Profile

An authenticated user without an existing profile is
redirected to the profile creation interface.

The user enters a username to create a new profile.
Location and preferred activity can subsequently be
configured through the profile editing interface.

New profiles receive the GeneralUser role.

Authorization is enforced by the backend rather than
relying solely on frontend navigation restrictions.

## 11. REST API Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | / | Service information |
| GET | /health | Database connectivity |
| POST | /auth/login | Authenticate and issue JWT |
| GET | /auth/check | Verify authentication |
| GET | /profiles | List profiles as administrator |
| GET | /profiles/me | Retrieve own profile |
| GET | /profiles/{profile_id} | Retrieve authorized profile |
| POST | /profiles | Create own profile |
| PUT | /profiles/{profile_id} | Update authorized profile |
| DELETE | /profiles/{profile_id} | Delete authorized profile |

Further endpoint information is available in
API_DOCUMENTATION.md.

## 12. Database Implementation

Database name: CountryTrustTrails

Database schema: CW2

The database contains nine tables:

1. Profile
2. Activity
3. Payment
4. Recommendations
5. Review
6. SavedTrail
7. SubscriptionTierConfig
8. Trails
9. UserProfileAuditLog

### Database View

- CW2.vw_UserProfileSummary

### Stored Procedures

- CW2.sp_CreateProfile
- CW2.sp_ReadProfile
- CW2.sp_UpdateProfile
- CW2.sp_DeleteProfile

### Audit Trigger

- CW2.trg_LogNewUserAddition

The backend uses a restricted SQL Server account instead
of the database administrator account.

## 13. Security Implementation

The implementation includes:

- External credential verification
- JWT signature validation
- JWT expiration
- Backend role-based access control
- Profile ownership verification
- Parameterised SQL queries
- Pydantic input validation
- Database constraints
- Restricted database permissions
- Environment-based secret management
- Restricted CORS configuration
- Safe frontend rendering using textContent
- Generic authentication and database error messages
- Nginx security response headers
- Loopback-only published application ports
- Exclusion of confidential files from GitHub

## 14. Data Preservation

SQL Server data is stored in a named Docker volume.

Stop the application using:

```bash
docker compose down
```

Restart the application using:

```bash
docker compose up -d
```

The persistent volume retains database records when
containers are removed and recreated.

Do not use docker compose down -v unless permanent
database removal is intentional.

Persistent storage does not replace an independent
database backup.

## 15. Testing

Testing included:

- Database table and constraint verification
- Stored procedure testing
- Audit trigger testing
- Authentication and authorization
- Swagger REST API testing
- Postman CRUD integration testing
- Successful and unsuccessful login
- Profile creation
- Profile retrieval
- Profile updating
- Profile deletion
- Administrator dashboard functionality
- Unauthorized access prevention
- Frontend profile creation and deletion verification
- Responsive frontend layout
- Docker container deployment
- Database connectivity
- Database persistence
- Isolated Docker Compose testing
- Database startup recovery and retry testing
- Docker Hub publication and pull verification

Detailed results are documented in TEST_CASES.md.

## 16. Defects Identified and Resolved

### Profile Creation Validation

The initial profile creation request included unsupported
location and activity fields, resulting in HTTP 422.

The frontend was corrected to submit only the username
when creating a profile.

Location and activity information can subsequently be
updated through the PUT endpoint.

### Database Startup Timing

A database availability issue occurred while restoring
the original Docker environment.

The initialization script was improved with a retry
mechanism to allow the existing database to finish
recovering before checking its initialization status.

## 17. Troubleshooting

### Port Conflict

If Docker reports that port 8000 or 8080 is unavailable,
stop any locally running Uvicorn or frontend servers
before retrying the deployment.

### Database Initialization Failure

Inspect the initializer logs:

```bash
docker compose logs --tail 50 db-init
```

### Backend Failure

```bash
docker compose logs --tail 50 backend
```

### Frontend Failure

```bash
docker compose logs --tail 50 frontend
```

Do not delete database volumes as a routine
troubleshooting measure.

## 18. Limitations and Future Improvements

- Authentication depends on the external University service.
- The deployment is intended for local academic demonstration.
- Production deployment should enforce HTTPS.
- Production database connections should use verified
  server certificates.
- Browser session tokens may be exposed if cross-site
  scripting vulnerabilities are introduced.
- Logout removes the browser token but does not immediately
  revoke an already issued JWT.
- Further automated integration and security testing
  would improve reliability.
- Independent database backup and recovery procedures
  should be implemented.
- Audit retention policies could be improved.

## 19. Author

Travis Tan Kang Xuan

GitHub: Travis-20

Docker Hub: cttprofileservice10

COMP2001 Information Management and Retrieval

Assessment 2 - Country Trust Trails ProfileService

Academic Year 2026/2027

## 20. Academic Purpose

This project was developed for academic assessment and
demonstrates database implementation, microservice
development, information security, REST API testing
and containerised application deployment.
