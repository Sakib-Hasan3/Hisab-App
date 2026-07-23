from pydantic import BaseModel
from datetime import date
from decimal import Decimal

class PublicDebtView(BaseModel):
    token: str
    creator_name: str | None = None
    amount: Decimal
    currency: str
    reason: str | None = None
    due_date: date | None = None
    status: str
    payment_method_type: str | None = None
    payment_account_number: str | None = None
