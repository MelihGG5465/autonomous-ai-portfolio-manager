from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api.fx import router as fx_router
from app.api.market_history import (
    router as market_history_router,
)
from app.api.markets import router as markets_router

from app.services.market_history_service import (
    market_history_service,
)
from app.services.market_scanner_service import (
    market_scanner_service,
)


@asynccontextmanager
async def lifespan(app: FastAPI):
    yield

    await market_scanner_service.close()
    await market_history_service.close()


app = FastAPI(
    title="Autonomous AI Portfolio Manager API",
    description=(
        "Backend API for market scanning, "
        "historical market data, FX conversion, "
        "portfolio management and autonomous AI trading."
    ),
    version="0.4.0",
    lifespan=lifespan,
)


app.include_router(
    markets_router,
    prefix="/api/v1",
    tags=["Markets"],
)

app.include_router(
    market_history_router,
    prefix="/api/v1",
    tags=["Market History"],
)

app.include_router(
    fx_router,
    prefix="/api/v1",
    tags=["FX"],
)


@app.get("/health")
async def health():
    return {
        "status": "ok",
        "service": "ai-portfolio-manager-backend",
        "version": "0.4.0",
    }