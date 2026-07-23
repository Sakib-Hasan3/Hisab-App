from sqlalchemy import Column, String, Boolean, ForeignKey
from sqlalchemy.dialects.postgresql import UUID
import uuid

from app.db.base import Base

class UserPaymentMethod(Base):
    __tablename__ = "payment_methods"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False)
    method_type = Column(String, nullable=False) # e.g., BKASH, NAGAD, ROCKET, BANK, CASH
    account_number = Column(String, nullable=False)
    is_default = Column(Boolean, default=False)
