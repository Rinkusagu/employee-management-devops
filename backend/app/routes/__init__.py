from fastapi import APIRouter

from app.routes import auth, departments, employees, health

api_router = APIRouter()
api_router.include_router(health.router)
api_router.include_router(auth.router, prefix="/api/auth", tags=["auth"])
api_router.include_router(employees.router, prefix="/api/employees", tags=["employees"])
api_router.include_router(departments.router, prefix="/api/departments", tags=["departments"])
