from pydantic import BaseModel, UUID4, Field
from datetime import datetime
from decimal import Decimal

class PaymentBase(BaseModel):
    amount: Decimal = Field(..., gt=0)
    method_type: str
    transaction_reference: str | None = None

class PaymentCreate(PaymentBase):
    pass

class PaymentUpdate(BaseModel):
    status: str

class PaymentInDBBase(PaymentBase):
    id: UUID4
    debt_id: UUID4
    status: str
    submitted_by_phone: str | None = None
    created_at: datetime
    confirmed_at: datetime | None = None

    class Config:
        from_attributes = True

class Payment(PaymentInDBBase):
    pass
