from sqlalchemy import Column, String, Numeric, DateTime, ForeignKey
from sqlalchemy.dialects.postgresql import UUID
import uuid
from datetime import datetime

from app.db.base import Base

class Payment(Base):
    __tablename__ = "payments"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    debt_id = Column(UUID(as_uuid=True), ForeignKey("debts.id"), nullable=False)
    amount = Column(Numeric(10, 2), nullable=False)
    method_type = Column(String, nullable=False)
    transaction_reference = Column(String, nullable=True)
    status = Column(String, default="PENDING") # PENDING, CONFIRMED, REJECTED
    submitted_by_phone = Column(String, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    confirmed_at = Column(DateTime, nullable=True)
