# Country Trust Trails - Test Cases

## 1. Testing Overview

Testing was conducted to evaluate the functionality,
security, database integrity, usability and deployment
of the Country Trust Trails ProfileService.

## 2. Test Environment

| Component | Environment |
|---|---|
| Operating System | Windows 11 |
| Development Environment | Visual Studio Code |
| Database | Microsoft SQL Server |
| Backend | Python and FastAPI |
| API Testing | Swagger UI |
| Browser | Google Chrome |
| Containerisation | Docker Desktop |
| Orchestration | Docker Compose |
| Image Registry | Docker Hub |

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
| DB10 | Restricted service account | Permitted operations succeed | Pass |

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
| API07 | POST /profiles in final Docker deployment | HTTP 201 and new profile | Pending |
| API08 | DELETE disposable profile in final Docker deployment | HTTP 200 and profile removed | Pending |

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
| FE12 | Create profile using unused valid account | New profile created | Pending |
| FE13 | Administrator deletes disposable profile | Temporary profile removed | Pending |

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

## 9. Database Persistence Test

### Objective

Verify that database records are preserved after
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

The updated location remains available after container
recreation because SQL Server uses a persistent named
Docker volume.

### Result

Pass.

Evidence:

- 111_Docker_Persistence_Before.png
- 112_Docker_Persistence_After.png

## 10. Selected Screenshot Evidence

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
| 114_DockerHub_SuccessfulPull.png | Docker Hub pull verification |
| 115_DockerHub_PublishedImageDeployment.png | Published image deployment |

Screenshot files are maintained separately as coursework
evidence.

## 11. Outstanding Testing

The following operations require further verification
using a disposable account and profile:

- Profile creation through the final Docker API.
- Profile creation through the frontend.
- Profile deletion through the final Docker API.
- Administrator deletion through the frontend.

Existing demonstration profiles should not be deleted
during routine testing because they contain associated
activity, review, subscription and saved trail records.

Further testing should also include:

- Expired JWT tokens.
- Database and authentication service interruptions.
- Automated integration tests.
- Database backup and recovery.

Pending tests must not be recorded as passed until
they have been performed successfully.

## 12. Evaluation

The completed tests demonstrate the core functionality
of the ProfileService, including authentication,
role-based access control, profile retrieval, profile
updating, containerised deployment and data persistence.

The system supports the required CRUD operations,
although additional end-to-end creation and deletion
verification is required in the final Docker environment.

The implementation provides a functional academic
microservice demonstration with opportunities for
improved automated testing and production security.
