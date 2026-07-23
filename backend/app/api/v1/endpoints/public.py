from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import Any

from app.api import dependencies
from app.models.debt import Debt
from app.models.user import User
from app.models.share_token import ShareToken
from app.models.payment_method import UserPaymentMethod
from app.schemas.public import PublicDebtView

router = APIRouter()

@router.get("/debts/{token}", response_model=PublicDebtView)
def read_public_debt(
    token: str,
    db: Session = Depends(dependencies.get_db),
) -> Any:
    """Read debt details securely using a share token."""
    share_token = db.query(ShareToken).filter(ShareToken.token == token, ShareToken.is_revoked == False).first()
    if not share_token:
        raise HTTPException(status_code=404, detail="Link not found or expired")
    
    debt = db.query(Debt).filter(Debt.id == share_token.debt_id).first()
    if not debt:
        raise HTTPException(status_code=404, detail="Debt not found")
        
    creator = db.query(User).filter(User.id == debt.creator_id).first()
    
    # Get payment method if assigned
    payment_method_type = None
    payment_account_number = None
    if debt.payment_method_id:
        pm = db.query(UserPaymentMethod).filter(UserPaymentMethod.id == debt.payment_method_id).first()
        if pm:
            payment_method_type = pm.method_type
            payment_account_number = pm.account_number

    # Increment usage count
    share_token.usage_count += 1
    db.commit()

    return PublicDebtView(
        token=token,
        creator_name=creator.full_name if creator else "Unknown",
        amount=debt.amount,
        currency=debt.currency,
        reason=debt.reason,
        due_date=debt.due_date,
        status=debt.status,
        payment_method_type=payment_method_type,
        payment_account_number=payment_account_number
    )

@router.post("/debts/{token}/confirm")
def confirm_public_debt(
    token: str,
    db: Session = Depends(dependencies.get_db),
) -> Any:
    """Confirm a debt from a public link."""
    share_token = db.query(ShareToken).filter(ShareToken.token == token, ShareToken.is_revoked == False).first()
    if not share_token:
        raise HTTPException(status_code=404, detail="Link not found or expired")
    
    debt = db.query(Debt).filter(Debt.id == share_token.debt_id).first()
    debt.status = "CONFIRMED"
    db.commit()
    
    # In a real app, send FCM notification to creator here
    return {"message": "Debt confirmed"}

@router.post("/debts/{token}/dispute")
def dispute_public_debt(
    token: str,
    db: Session = Depends(dependencies.get_db),
) -> Any:
    """Dispute a debt from a public link."""
    share_token = db.query(ShareToken).filter(ShareToken.token == token, ShareToken.is_revoked == False).first()
    if not share_token:
        raise HTTPException(status_code=404, detail="Link not found or expired")
    
    debt = db.query(Debt).filter(Debt.id == share_token.debt_id).first()
    debt.status = "DISPUTED"
    db.commit()
    
    # In a real app, send FCM notification to creator here
    return {"message": "Debt disputed"}
