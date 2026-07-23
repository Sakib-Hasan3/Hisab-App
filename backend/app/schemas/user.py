from pydantic import BaseModel, UUID4, Field
from datetime import datetime

class UserBase(BaseModel):
    phone_number: str = Field(..., max_length=15, description="Phone number with country code")
    full_name: str | None = None

class UserCreate(UserBase):
    pass

class UserUpdate(BaseModel):
    full_name: str | None = None
    is_active: bool | None = None

class UserInDBBase(UserBase):
    id: UUID4
    is_active: bool
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True

class User(UserInDBBase):
    pass
