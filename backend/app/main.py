import asyncio
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from prometheus_client import CONTENT_TYPE_LATEST, Counter, generate_latest
from starlette.responses import Response

from app.config import get_settings
from app.database import Base, SessionLocal, engine
from app.models import Department, Employee  # noqa: F401
from app.routes import api_router
from app.services.employee import seed_departments

settings = get_settings()

REQUEST_COUNT = Counter(
    "ems_http_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "status"],
)


@asynccontextmanager
async def lifespan(_: FastAPI):
    # Retry DB init — Postgres may still be starting on Kind.
    last_error: Exception | None = None
    for attempt in range(1, 31):
        try:
            Base.metadata.create_all(bind=engine)
            db = SessionLocal()
            try:
                seed_departments(db)
            finally:
                db.close()
            last_error = None
            break
        except Exception as exc:  # noqa: BLE001 — retry any DB connect failure
            last_error = exc
            await asyncio.sleep(2)
    if last_error is not None:
        raise last_error
    yield


app = FastAPI(
    title="Employee Management System API",
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(api_router)


@app.middleware("http")
async def metrics_middleware(request, call_next):
    response = await call_next(request)
    endpoint = request.url.path
    REQUEST_COUNT.labels(request.method, endpoint, str(response.status_code)).inc()
    return response


@app.get("/metrics")
def metrics() -> Response:
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)
