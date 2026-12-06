from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class ProfileCreate(BaseModel):
    model_config = ConfigDict(
        extra="forbid",
        str_strip_whitespace=True,
        json_schema_extra={
            "example": {
                "username": "New Trail User"
            }
        }
    )

    username: str = Field(
        min_length=1,
        max_length=50,
        description="Unique username for the new user profile."
    )



class ProfileUpdate(BaseModel):
    model_config = ConfigDict(
        extra="forbid",
        str_strip_whitespace=True,
        json_schema_extra={
            "example": {
                "username": "Grace Hopper",
                "user_location": "Devon, UK",
                "preferred_activity_type": "Hike"
            }
        }
    )

    username: str = Field(
        min_length=1,
        max_length=50,
        description="Unique username of the user profile."
    )

    user_location: str | None = Field(
        max_length=100,
        description="User's geographical location."
    )

    preferred_activity_type: Literal[
        "Hike", "Run", "Bike"
    ] | None = Field(
        description="Preferred trail activity: Hike, Run or Bike."
    )

