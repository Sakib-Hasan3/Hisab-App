from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import Any

from app.api import dependencies
from app.models.user import User
from app.schemas.user import User as UserSchema, UserUpdate

router = APIRouter()

@router.get("/me", response_model=UserSchema)
def read_user_me(
    current_user: User = Depends(dependencies.get_current_user),
) -> Any:
    """Get current user."""
    return current_user

@router.patch("/me", response_model=UserSchema)
def update_user_me(
    user_in: UserUpdate,
    db: Session = Depends(dependencies.get_db),
    current_user: User = Depends(dependencies.get_current_user),
) -> Any:
    """Update current user."""
    if user_in.full_name is not None:
        current_user.full_name = user_in.full_name
    db.commit()
    db.refresh(current_user)
    return current_user
