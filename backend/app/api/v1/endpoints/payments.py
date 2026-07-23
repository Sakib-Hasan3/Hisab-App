from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import Any, List
from uuid import UUID

from app.api import dependencies
from app.models.user import User
from app.models.debt import Debt
from app.models.payment import Payment
from app.models.share_token import ShareToken
from app.schemas.payment import Payment as PaymentSchema, PaymentCreate

router = APIRouter()

@router.get("/debts/{debt_id}/payments", response_model=List[PaymentSchema])
def read_payments(
    debt_id: UUID,
    db: Session = Depends(dependencies.get_db),
    current_user: User = Depends(dependencies.get_current_user),
) -> Any:
    """Retrieve payments for a specific debt."""
    debt = db.query(Debt).filter(Debt.id == debt_id).first()
    if not debt:
        raise HTTPException(status_code=404, detail="Debt not found")
    if debt.creator_id != current_user.id and debt.other_party_id != current_user.id:
        raise HTTPException(status_code=403, detail="Not enough permissions")
        
    payments = db.query(Payment).filter(Payment.debt_id == debt_id).all()
    return payments

@router.post("/public/debts/{token}/payment")
def submit_public_payment(
    token: str,
    payment_in: PaymentCreate,
    db: Session = Depends(dependencies.get_db),
) -> Any:
    """Submit a payment via public link."""
    share_token = db.query(ShareToken).filter(ShareToken.token == token, ShareToken.is_revoked == False).first()
    if not share_token:
        raise HTTPException(status_code=404, detail="Link not found or expired")
    
    debt = db.query(Debt).filter(Debt.id == share_token.debt_id).first()
    if not debt:
        raise HTTPException(status_code=404, detail="Debt not found")

    new_payment = Payment(
        debt_id=debt.id,
        amount=payment_in.amount,
        method_type=payment_in.method_type,
        transaction_reference=payment_in.transaction_reference,
        status="PENDING"
    )
    db.add(new_payment)
    db.commit()
    db.refresh(new_payment)

    # Note: Trigger FCM to notify creator
    return {"message": "Payment submitted successfully"}

@router.post("/payments/{id}/confirm")
def confirm_payment(
    id: UUID,
    db: Session = Depends(dependencies.get_db),
    current_user: User = Depends(dependencies.get_current_user),
) -> Any:
    """Confirm a payment and update debt status."""
    payment = db.query(Payment).filter(Payment.id == id).first()
    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")
        
    debt = db.query(Debt).filter(Debt.id == payment.debt_id).first()
    if debt.creator_id != current_user.id:
        raise HTTPException(status_code=403, detail="Only creator can confirm payments")
        
    payment.status = "CONFIRMED"
    payment.confirmed_at = datetime.utcnow()
    
    # Calculate totals
    confirmed_payments = db.query(Payment).filter(
        Payment.debt_id == debt.id, Payment.status == "CONFIRMED"
    ).all()
    total_paid = sum(p.amount for p in confirmed_payments)
    
    if total_paid >= debt.amount:
        debt.status = "SETTLED"
    else:
        debt.status = "PARTIALLY_PAID"

    db.commit()
    return {"message": "Payment confirmed"}
