from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import Any, List
from uuid import UUID

from app.api import dependencies
from app.models.user import User
from app.models.payment_method import UserPaymentMethod
from app.schemas.payment_method import PaymentMethod, PaymentMethodCreate, PaymentMethodUpdate

router = APIRouter()

@router.get("/", response_model=List[PaymentMethod])
def read_payment_methods(
    db: Session = Depends(dependencies.get_db),
    current_user: User = Depends(dependencies.get_current_user),
) -> Any:
    """Retrieve user's payment methods."""
    methods = db.query(UserPaymentMethod).filter(UserPaymentMethod.user_id == current_user.id).all()
    return methods

@router.post("/", response_model=PaymentMethod)
def create_payment_method(
    method_in: PaymentMethodCreate,
    db: Session = Depends(dependencies.get_db),
    current_user: User = Depends(dependencies.get_current_user),
) -> Any:
    """Create a payment method for current user."""
    # If is_default is true, set others to false
    if method_in.is_default:
        db.query(UserPaymentMethod).filter(UserPaymentMethod.user_id == current_user.id).update({"is_default": False})
    
    new_method = UserPaymentMethod(
        user_id=current_user.id,
        method_type=method_in.method_type,
        account_number=method_in.account_number,
        is_default=method_in.is_default,
    )
    db.add(new_method)
    db.commit()
    db.refresh(new_method)
    return new_method

@router.delete("/{id}", response_model=PaymentMethod)
def delete_payment_method(
    id: UUID,
    db: Session = Depends(dependencies.get_db),
    current_user: User = Depends(dependencies.get_current_user),
) -> Any:
    """Delete a payment method."""
    method = db.query(UserPaymentMethod).filter(
        UserPaymentMethod.id == id, UserPaymentMethod.user_id == current_user.id
    ).first()
    if not method:
        raise HTTPException(status_code=404, detail="Payment method not found")
    
    db.delete(method)
    db.commit()
    return method
