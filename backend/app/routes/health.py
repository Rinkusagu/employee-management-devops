from fastapi import APIRouter, Depends, Response, status
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.database import get_db

router = APIRouter(tags=["health"])


@router.get("/live")
def live() -> dict:
    """Process liveness — no DB dependency (safe for Kind probe pressure)."""
    return {"status": "ok"}


@router.get("/health")
def health(response: Response, db: Session = Depends(get_db)) -> dict:
    """Readiness — requires Postgres. Returns 503 if DB is unreachable."""
    try:
        db.execute(text("SELECT 1"))
        return {"status": "ok", "database": "up"}
    except Exception:
        response.status_code = status.HTTP_503_SERVICE_UNAVAILABLE
        return {"status": "degraded", "database": "down"}
