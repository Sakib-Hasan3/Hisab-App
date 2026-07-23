from pydantic import BaseModel, UUID4, Field

class PaymentMethodBase(BaseModel):
    method_type: str = Field(..., description="bKash, Nagad, Rocket, Bank, Cash")
    account_number: str
    is_default: bool = False

class PaymentMethodCreate(PaymentMethodBase):
    pass

class PaymentMethodUpdate(BaseModel):
    method_type: str | None = None
    account_number: str | None = None
    is_default: bool | None = None

class PaymentMethodInDBBase(PaymentMethodBase):
    id: UUID4
    user_id: UUID4

    class Config:
        from_attributes = True

class PaymentMethod(PaymentMethodInDBBase):
    pass
