import secrets
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import or_
from typing import Any, List
from uuid import UUID

from app.api import dependencies
from app.models.user import User
from app.models.debt import Debt
from app.models.share_token import ShareToken
from app.schemas.debt import Debt as DebtSchema, DebtCreate, DebtUpdate

router = APIRouter()

@router.get("/", response_model=List[DebtSchema])
def read_debts(
    db: Session = Depends(dependencies.get_db),
    current_user: User = Depends(dependencies.get_current_user),
    skip: int = 0,
    limit: int = 100,
) -> Any:
    """Retrieve debts where current user is creator or other party."""
    debts = db.query(Debt).filter(
        or_(Debt.creator_id == current_user.id, Debt.other_party_id == current_user.id)
    ).offset(skip).limit(limit).all()
    return debts

@router.post("/", response_model=DebtSchema)
def create_debt(
    debt_in: DebtCreate,
    db: Session = Depends(dependencies.get_db),
    current_user: User = Depends(dependencies.get_current_user),
) -> Any:
    """Create a new debt record."""
    # Check if the other party is already a registered user
    other_party = db.query(User).filter(User.phone_number == debt_in.other_party_phone).first()
    other_party_id = other_party.id if other_party else None

    new_debt = Debt(
        creator_id=current_user.id,
        type=debt_in.type,
        other_party_phone=debt_in.other_party_phone,
        other_party_id=other_party_id,
        amount=debt_in.amount,
        currency=debt_in.currency,
        reason=debt_in.reason,
        due_date=debt_in.due_date,
        payment_method_id=debt_in.payment_method_id,
        status="PENDING"
    )
    db.add(new_debt)
    db.commit()
    db.refresh(new_debt)

    # Generate a share token
    token_str = secrets.token_urlsafe(32)
    share_token = ShareToken(debt_id=new_debt.id, token=token_str)
    db.add(share_token)
    db.commit()

    return new_debt

@router.get("/{id}", response_model=DebtSchema)
def read_debt(
    id: UUID,
    db: Session = Depends(dependencies.get_db),
    current_user: User = Depends(dependencies.get_current_user),
) -> Any:
    """Get a specific debt by ID."""
    debt = db.query(Debt).filter(Debt.id == id).first()
    if not debt:
        raise HTTPException(status_code=404, detail="Debt not found")
    if debt.creator_id != current_user.id and debt.other_party_id != current_user.id:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    return debt

@router.patch("/{id}", response_model=DebtSchema)
def update_debt(
    id: UUID,
    debt_in: DebtUpdate,
    db: Session = Depends(dependencies.get_db),
    current_user: User = Depends(dependencies.get_current_user),
) -> Any:
    """Update a debt."""
    debt = db.query(Debt).filter(Debt.id == id).first()
    if not debt:
        raise HTTPException(status_code=404, detail="Debt not found")
    if debt.creator_id != current_user.id:
        raise HTTPException(status_code=403, detail="Only creator can update")

    update_data = debt_in.model_dump(exclude_unset=True)
    for field, value in update_data.items():
        setattr(debt, field, value)
    
    db.commit()
    db.refresh(debt)
    return debt
