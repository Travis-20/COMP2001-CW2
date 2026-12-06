import logging
from contextlib import closing
from app.schemas import ProfileCreate, ProfileUpdate

import pyodbc
from fastapi import APIRouter, Depends, HTTPException

from app.auth import authenticate_user
from app.database import get_connection

logger = logging.getLogger(__name__)

router = APIRouter(
    prefix="/profiles",
    tags=["Profiles"]
)


def get_profile_data(cursor, profile_id):
    """Retrieve profile information and saved trails."""

    cursor.execute(
        "EXEC CW2.sp_ReadProfile @ProfileID = ?",
        profile_id
    )

    row = cursor.fetchone()

    if row is None:
        raise HTTPException(
            status_code=404,
            detail="Profile not found."
        )

    columns = [column[0] for column in cursor.description]
    profile = dict(zip(columns, row))

    # Retrieve actual saved trail details
    cursor.execute(
        """
        SELECT
            t.TrailID,
            t.TrailName,
            t.TrailLocation,
            t.DifficultyRating,
            st.SavedAt
        FROM CW2.SavedTrail AS st
        INNER JOIN CW2.Trails AS t
            ON st.TrailID = t.TrailID
        WHERE st.ProfileID = ?
        ORDER BY st.SavedAt DESC, t.TrailID
        """,
        profile_id
    )

    columns = [column[0] for column in cursor.description]

    profile["SavedTrails"] = [
        dict(zip(columns, row))
        for row in cursor.fetchall()
    ]

    return profile


# View own profile
@router.get(
    "/me",
    summary="Retrieve own profile",
    description=(
        "Returns the authenticated user's profile, preferences, "
        "subscription information, activity statistics and saved trails."
    ),
    responses={
        200: {"description": "Profile retrieved successfully"},
        401: {"description": "Missing or invalid credentials"},
        404: {"description": "Profile not found"},
        503: {"description": "Database or authentication service unavailable"}
    }
)


def read_own_profile(
    email: str = Depends(authenticate_user)
):
    try:
        with closing(get_connection()) as connection:
            cursor = connection.cursor()

            cursor.execute(
                """
                SELECT ProfileID
                FROM CW2.Profile
                WHERE Email = ?
                """,
                email
            )

            user = cursor.fetchone()

            if user is None:
                raise HTTPException(
                    status_code=404,
                    detail="Profile not found."
                )

            return get_profile_data(cursor, user[0])

    except (pyodbc.Error, RuntimeError):
        logger.exception("Unable to retrieve profile.")

        raise HTTPException(
            status_code=503,
            detail="Database service unavailable."
        )


# Retrieve all profiles (Administrator only)
@router.get(
    "",
    summary="Retrieve all user profiles",
    description=(
        "Returns a list of registered user profiles. "
        "Only administrators are permitted to access this endpoint."
    ),
    responses={
        200: {"description": "Profiles retrieved successfully"},
        401: {"description": "Authentication required"},
        403: {"description": "Access denied"},
        503: {"description": "Database service unavailable"}
    }
)
def list_profiles(
    email: str = Depends(authenticate_user)
):
    try:
        with closing(get_connection()) as connection:
            cursor = connection.cursor()

            # Verify administrator permissions
            cursor.execute(
                """
                SELECT AccessRole
                FROM CW2.Profile WITH (HOLDLOCK)
                WHERE Email = ?
                """,
                email
            )

            user = cursor.fetchone()

            if user is None or user[0] != "Administrator":
                raise HTTPException(
                    status_code=403,
                    detail="Access denied."
                )

            # Retrieve all registered profiles
            cursor.execute(
                """
                SELECT
                    ProfileID,
                    Username,
                    Email,
                    UserLocation,
                    PreferredActivityType,
                    AccessRole
                FROM CW2.Profile
                ORDER BY ProfileID
                """
            )

            columns = [
                column[0]
                for column in cursor.description
            ]

            profiles = [
                dict(zip(columns, row))
                for row in cursor.fetchall()
            ]

            return profiles

    except (pyodbc.Error, RuntimeError):
        logger.exception("Unable to retrieve user profiles.")

        raise HTTPException(
            status_code=503,
            detail="Database service unavailable."
        )


# View a specific profile
@router.get(
    "/{profile_id}",
    summary="Retrieve a profile by ID",
    description=(
        "Retrieves a user profile using its unique ProfileID. "
        "General users can retrieve their own profile, while "
        "administrators can retrieve any existing profile."
    ),
    responses={
        200: {"description": "Profile retrieved successfully"},
        401: {"description": "Missing or invalid credentials"},
        403: {"description": "Access denied"},
        404: {"description": "Profile not found"},
        503: {"description": "Database or authentication service unavailable"}
    }
)


def read_profile(
    profile_id: int,
    email: str = Depends(authenticate_user)
):
    try:
        with closing(get_connection()) as connection:
            cursor = connection.cursor()

            # Retrieve authenticated user's permissions
            cursor.execute(
                """
                SELECT ProfileID, AccessRole
                FROM CW2.Profile
                WHERE Email = ?
                """,
                email
            )

            user = cursor.fetchone()

            if user is None:
                raise HTTPException(
                    status_code=403,
                    detail="Access denied."
                )

            current_profile_id = user[0]
            access_role = user[1]

            # Only the owner or administrator may access
            if (
                current_profile_id != profile_id
                and access_role != "Administrator"
            ):
                raise HTTPException(
                    status_code=403,
                    detail="Access denied."
                )

            return get_profile_data(cursor, profile_id)

    except (pyodbc.Error, RuntimeError):
        logger.exception("Unable to retrieve profile.")

        raise HTTPException(
            status_code=503,
            detail="Database service unavailable."
        )


# Create own profile
@router.post(
    "",
    status_code=201,    
    summary="Create a user profile",
    description=(
        "Creates a new profile using the authenticated user's email. "
        "New profiles receive the GeneralUser role. "
        "Duplicate usernames and email addresses are rejected."
    ),

    responses={
    201: {"description": "Profile created successfully"},
    401: {"description": "Missing or invalid credentials"},
    409: {"description": "Profile or username already exists"},
    503: {"description": "Database or authentication service unavailable"}
}

)
def create_profile(
    data: ProfileCreate,
    email: str = Depends(authenticate_user)
):
    if len(email) > 100:
        raise HTTPException(
            status_code=422,
            detail="Email exceeds the supported length."
        )

    try:
        with closing(get_connection()) as connection:
            cursor = connection.cursor()

            # Prevent duplicate profiles
            cursor.execute(
                """
                SELECT ProfileID
                FROM CW2.Profile
                WHERE Email = ?
                """,
                email
            )

            if cursor.fetchone() is not None:
                raise HTTPException(
                    status_code=409,
                    detail="Profile already exists."
                )

            # Check username availability
            cursor.execute(
                """
                SELECT ProfileID
                FROM CW2.Profile
                WHERE Username = ?
                """,
                data.username
            )

            if cursor.fetchone() is not None:
                raise HTTPException(
                    status_code=409,
                    detail="Username already exists."
                )

            # Execute CREATE stored procedure
            cursor.execute(
                """
                EXEC CW2.sp_CreateProfile
                    @Username = ?,
                    @Email = ?
                """,
                data.username,
                email
            )

            new_profile_id = cursor.fetchone()[0]

            profile = get_profile_data(
                cursor, new_profile_id
            )

            connection.commit()

            return profile

    except pyodbc.IntegrityError:
        raise HTTPException(
            status_code=409,
            detail="Profile data conflicts with existing records."
        )

    except (pyodbc.Error, RuntimeError):
        logger.exception("Unable to create profile.")

        raise HTTPException(
            status_code=503,
            detail="Database service unavailable."
        )


# Update a user profile
@router.put(
    "/{profile_id}",
    summary="Update a user profile",
    description=(
        "Updates the username, location and preferred activity type "
        "of an existing profile. General users can update their own "
        "profile, while administrators can update other profiles. "
        "Email addresses and access roles cannot be modified."
    ),

 responses={
    200: {"description": "Profile updated successfully"},
    401: {"description": "Missing or invalid credentials"},
    403: {"description": "Access denied"},
    404: {"description": "Profile not found"},
    409: {"description": "Username already exists or profile data conflicts"},
    503: {"description": "Database or authentication service unavailable"}
}

)
def update_profile(
    profile_id: int,
    data: ProfileUpdate,
    email: str = Depends(authenticate_user)
):
    try:
        with closing(get_connection()) as connection:
            cursor = connection.cursor()

            # Retrieve authenticated user's permissions
            cursor.execute(
                """
                SELECT ProfileID, AccessRole
                FROM CW2.Profile WITH (UPDLOCK, HOLDLOCK)
                WHERE Email = ?
                """,
                email
            )

            user = cursor.fetchone()

            if user is None:
                raise HTTPException(
                    status_code=403,
                    detail="Access denied."
                )

            current_profile_id = user[0]
            access_role = user[1]

            # Check ownership or administrator permissions
            if (
                current_profile_id != profile_id
                and access_role != "Administrator"
            ):
                raise HTTPException(
                    status_code=403,
                    detail="Access denied."
                )

            # Verify target profile exists
            cursor.execute(
                """
                SELECT ProfileID
                FROM CW2.Profile WITH (UPDLOCK, HOLDLOCK)
                WHERE ProfileID = ?
                """,
                profile_id
            )

            if cursor.fetchone() is None:
                raise HTTPException(
                    status_code=404,
                    detail="Profile not found."
                )

            # Prevent duplicate usernames
            cursor.execute(
                """
                SELECT ProfileID
                FROM CW2.Profile
                WHERE Username = ?
                  AND ProfileID <> ?
                """,
                data.username,
                profile_id
            )

            if cursor.fetchone() is not None:
                raise HTTPException(
                    status_code=409,
                    detail="Username already exists."
                )

            # Execute UPDATE stored procedure
            cursor.execute(
                """
                EXEC CW2.sp_UpdateProfile
                    @ProfileID = ?,
                    @Username = ?,
                    @UserLocation = ?,
                    @PreferredActivityType = ?
                """,
                profile_id,
                data.username,
                data.user_location,
                data.preferred_activity_type
            )

            profile = get_profile_data(
                cursor, profile_id
            )

            connection.commit()

            return profile

    except pyodbc.IntegrityError:
        raise HTTPException(
            status_code=409,
            detail="Profile data conflicts with existing records."
        )

    except (pyodbc.Error, RuntimeError):
        logger.exception("Unable to update profile.")

        raise HTTPException(
            status_code=503,
            detail="Database service unavailable."
        )

# Delete a user profile
@router.delete(
    "/{profile_id}",    
    summary="Delete a user profile",
    description=(
        "Deletes an existing user profile and its associated database "
        "records using a SQL Server stored procedure. General users "
        "can delete their own profile, while administrators can "
        "delete other profiles."
    ),

  responses={
    200: {"description": "Profile deleted successfully"},
    401: {"description": "Missing or invalid credentials"},
    403: {"description": "Access denied"},
    404: {"description": "Profile not found"},
    503: {"description": "Database or authentication service unavailable"}
}

)
def delete_profile(
    profile_id: int,
    email: str = Depends(authenticate_user)
):
    try:
        with closing(get_connection()) as connection:
            cursor = connection.cursor()

            # Retrieve authenticated user's permissions
            cursor.execute(
                """
                SELECT ProfileID, AccessRole
                FROM CW2.Profile WITH (UPDLOCK, HOLDLOCK)
                WHERE Email = ?
                """,
                email
            )

            user = cursor.fetchone()

            if user is None:
                raise HTTPException(
                    status_code=403,
                    detail="Access denied."
                )

            current_profile_id = user[0]
            access_role = user[1]

            # Check ownership or administrator permissions
            if (
                current_profile_id != profile_id
                and access_role != "Administrator"
            ):
                raise HTTPException(
                    status_code=403,
                    detail="Access denied."
                )

            # Check whether the target profile exists
            cursor.execute(
                """
                SELECT ProfileID
                FROM CW2.Profile WITH (UPDLOCK, HOLDLOCK)
                WHERE ProfileID = ?
                """,
                profile_id
            )

            if cursor.fetchone() is None:
                raise HTTPException(
                    status_code=404,
                    detail="Profile not found."
                )

            # Execute DELETE stored procedure
            cursor.execute(
                """
                EXEC CW2.sp_DeleteProfile
                    @ProfileID = ?
                """,
                profile_id
            )

            # Verify successful deletion
            cursor.execute(
                """
                SELECT ProfileID
                FROM CW2.Profile
                WHERE ProfileID = ?
                """,
                profile_id
            )

            if cursor.fetchone() is not None:
                raise RuntimeError(
                    "Profile deletion failed."
                )

            connection.commit()

            return {
                "message": "Profile deleted successfully.",
                "ProfileID": profile_id
            }

    except (pyodbc.Error, RuntimeError):
        logger.exception("Unable to delete profile.")

        raise HTTPException(
            status_code=503,
            detail="Database service unavailable."
        )
