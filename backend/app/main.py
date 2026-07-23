from fastapi import FastAPI
from fastapi.responses import HTMLResponse
import os
from app.core.config import settings
from app.api.v1.api import api_router

app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    openapi_url=f"{settings.API_V1_STR}/openapi.json"
)

app.include_router(api_router, prefix=settings.API_V1_STR)

@app.get("/pay/{token}", response_class=HTMLResponse)
def serve_pay_portal(token: str):
    template_path = os.path.join(os.path.dirname(__file__), "..", "templates", "pay.html")
    with open(template_path, "r") as f:
        return f.read()

@app.get("/")
def read_root():
    return {"message": "Welcome to Hisab API"}
