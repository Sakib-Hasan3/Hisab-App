from pydantic import BaseModel, UUID4, Field
from datetime import datetime, date
from decimal import Decimal

class DebtBase(BaseModel):
    type: str = Field(..., description="RECEIVABLE or PAYABLE")
    other_party_phone: str = Field(..., max_length=15)
    amount: Decimal = Field(..., max_digits=10, decimal_places=2, gt=0)
    currency: str = "BDT"
    reason: str | None = None
    due_date: date | None = None
    payment_method_id: UUID4 | None = None

class DebtCreate(DebtBase):
    pass

class DebtUpdate(BaseModel):
    amount: Decimal | None = None
    reason: str | None = None
    due_date: date | None = None
    payment_method_id: UUID4 | None = None
    status: str | None = None

class DebtInDBBase(DebtBase):
    id: UUID4
    creator_id: UUID4
    other_party_id: UUID4 | None = None
    status: str
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True

class Debt(DebtInDBBase):
    pass
