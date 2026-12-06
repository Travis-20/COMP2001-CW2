# Country Trust Trails - ProfileService

## Project Overview

This project implements the ProfileService microservice for
the Country Trust Trails application as part of COMP2001
Information Management and Retrieval, Assessment 2 (CW2).

The microservice enables authenticated users to create, read,
update and delete profiles while maintaining information
privacy, integrity, security and preservation.

## Main Features

- University of Plymouth Authenticator integration
- JWT and HTTP Basic Authentication
- Role-based access control
- Member and administrator dashboards
- User profile management
- Activity statistics and saved trails
- Subscription information
- RESTful CRUD operations
- Interactive Swagger API documentation
- SQL Server stored procedures and audit trigger
- Responsive frontend interface
- Docker Compose deployment
- Persistent database storage

## Technology Stack

| Component | Technology |
|---|---|
| Frontend | HTML, CSS, JavaScript |
| Web Server | Nginx |
| Backend | Python and FastAPI |
| Database | Microsoft SQL Server 2022 |
| Database Driver | PyODBC and ODBC Driver 18 |
| Authentication | University Authenticator and JWT |
| Containerisation | Docker |
| Orchestration | Docker Compose |
| Version Control | Git and GitHub |

## System Architecture

Browser
  -> Nginx Frontend
  -> FastAPI Backend
  -> SQL Server Database
  -> Persistent Docker Volume

The backend communicates with the University Authenticator
to verify user credentials.

A temporary database initialisation container creates the
database, CW2 schema, tables, sample data, views, stored
procedures, trigger and restricted database account.

## Project Structure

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
│   ├── SQL implementation scripts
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

## Docker Hub Images

Backend:

https://hub.docker.com/r/cttprofileservice10/countrytrust-profileservice

Frontend:

https://hub.docker.com/r/cttprofileservice10/countrytrust-frontend

Both application images use the version tag `1.0`.

## Installation and Deployment

### Prerequisites

- Docker Desktop or Docker Engine
- Docker Compose
- Git
- Python 3 for generating environment secrets
- Internet access for image downloads and authentication
- Valid University Authenticator credentials

### Step 1: Obtain the Source Code

Clone this repository using the GitHub Code button and
open the downloaded project directory in a terminal.

### Step 2: Configure Environment Secrets

For a fresh installation without an existing .env file,
run the following command in the project root:

```bash
python -c "from pathlib import Path; import secrets; Path('.env').open('x', encoding='utf-8').write('MSSQL_SA_PASSWORD=Aa1'+secrets.token_hex(24)+'\nCOMPOSE_DB_PASSWORD=Aa1'+secrets.token_hex(24)+'\nCOMPOSE_JWT_SECRET_KEY='+secrets.token_hex(32)+'\n')"
```

On systems where Python is named python3, replace python
with python3.

Do not overwrite an existing .env file belonging to an
initialized deployment.

Keep all environment secrets private. The .env file must
not be committed to GitHub.

### Step 3: Pull and Start the Application

```bash
docker compose up -d --no-build --pull always
```

Alternatively, build the application from source:

```bash
docker compose up -d --build
```

### Step 4: Verify Container Status

```bash
docker compose ps -a
```

Expected service status:

| Service | Expected Status |
|---|---|
| database | Healthy |
| db-init | Exited (0) |
| backend | Healthy |
| frontend | Running |

The db-init container exits after successful database
initialisation. This is expected behaviour.

### Step 5: Access the Application

| Service | URL |
|---|---|
| Frontend | http://127.0.0.1:8080 |
| Backend | http://127.0.0.1:8000 |
| Swagger UI | http://127.0.0.1:8000/docs |
| Backend health | http://127.0.0.1:8000/health |
| Proxy health | http://127.0.0.1:8080/api/health |

## Demonstration Accounts

| Name | Email | Role |
|---|---|---|
| Grace Hopper | grace@plymouth.ac.uk | GeneralUser |
| Tim Berners-Lee | tim@plymouth.ac.uk | Administrator |
| Ada Lovelace | ada@plymouth.ac.uk | GeneralUser |

Use the corresponding credentials supplied by the
University Authenticator. Passwords are intentionally
excluded from this repository.

## User Roles

### GeneralUser

- View own profile
- Update own profile
- View activity statistics
- View saved trails
- View subscription information
- Create a profile after successful authentication
- Delete own profile through the authorised API

### Administrator

- View all registered profiles
- Search profiles
- View and update user profiles
- Delete user profiles
- Manage own profile

Authorization is enforced by the backend API rather than
relying solely on frontend navigation restrictions.

## REST API Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | / | Service information |
| GET | /health | Database connectivity |
| POST | /auth/login | Authenticate and issue JWT |
| GET | /auth/check | Verify authentication |
| GET | /profiles | List profiles as administrator |
| GET | /profiles/me | Retrieve own profile |
| GET | /profiles/{profile_id} | Retrieve authorised profile |
| POST | /profiles | Create own profile |
| PUT | /profiles/{profile_id} | Update authorised profile |
| DELETE | /profiles/{profile_id} | Delete authorised profile |

Further information is provided in API_DOCUMENTATION.md.

## Database Implementation

Database name: CountryTrustTrails

Database schema: CW2

The database contains the following tables:

1. Profile
2. Activity
3. Payment
4. Recommendations
5. Review
6. SavedTrail
7. SubscriptionTierConfig
8. Trails
9. UserProfileAuditLog

The implementation includes a profile summary view,
four CRUD stored procedures and an audit trigger that
records new profile additions.

The backend uses a restricted SQL Server account instead
of the database administrator account.

## Security Implementation

Security measures include:

- External credential verification
- JWT expiration and signature validation
- Backend role-based access control
- Profile ownership verification
- Parameterised SQL queries
- Input validation
- Restricted database permissions
- Environment-based secret management
- Restricted CORS configuration
- Safe frontend rendering using textContent
- Generic authentication and database error messages
- Loopback-only published application ports
- Nginx security response headers

## Data Preservation

SQL Server data is stored in a named Docker volume.

Stop the deployment using:

```bash
docker compose down
```

Restart the deployment using:

```bash
docker compose up -d
```

The persistent volume retains database records when
containers are removed and recreated.

Do not use docker compose down -v unless permanent
database removal is intentional.

Persistent storage is not a substitute for an independent
database backup.

## Testing

Testing covers:

- Successful and unsuccessful authentication
- Profile retrieval and updating
- Administrator dashboard functionality
- Role-based access restrictions
- Unauthorised profile access prevention
- Logout and unauthenticated access
- Responsive frontend layout
- Docker container deployment
- Database connectivity
- Database persistence
- Docker Hub image publication and pull verification

Detailed results and outstanding tests are documented
in TEST_CASES.md.

## Limitations and Future Improvements

- Authentication depends on the external University service.
- The deployment is intended for local coursework demonstration.
- Production deployment should use HTTPS and stronger
  secret-management mechanisms.
- Browser session tokens remain exposed to JavaScript-based
  attacks if cross-site scripting vulnerabilities are introduced.
- Further automated integration and security testing
  would improve reliability.
- Independent database backup and recovery procedures
  should be developed for production use.

## Author

Travis Tan Kang Xuan

COMP2001 Information Management and Retrieval

Assessment 2 - Country Trust Trails ProfileService

Academic Year 2026/2027

## Academic Purpose

This project was developed for academic assessment
and demonstrates database implementation, microservice
development, information security and containerised
application deployment.
