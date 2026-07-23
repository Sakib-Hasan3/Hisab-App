from fastapi import APIRouter
from app.api.v1.endpoints import auth, users, payment_methods, debts, public, payments, google_auth

api_router = APIRouter()
api_router.include_router(auth.router, prefix="/auth", tags=["auth"])
api_router.include_router(google_auth.router, prefix="/auth", tags=["auth"])
api_router.include_router(users.router, prefix="/users", tags=["users"])
api_router.include_router(payment_methods.router, prefix="/payment-methods", tags=["payment_methods"])
api_router.include_router(debts.router, prefix="/debts", tags=["debts"])
api_router.include_router(public.router, prefix="/public", tags=["public"])
api_router.include_router(payments.router, tags=["payments"])
