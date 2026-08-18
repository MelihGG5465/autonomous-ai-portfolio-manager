from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api.fx import router as fx_router
from app.api.markets import router as markets_router
from app.services.binance_market_service import binance_market_service


@asynccontextmanager
async def lifespan(app: FastAPI):
    yield

    await binance_market_service.close()


app = FastAPI(
    title="Autonomous AI Portfolio Manager API",
    description=(
        "Backend API for market data, FX conversion, "
        "portfolio management and AI trading."
    ),
    version="0.2.0",
    lifespan=lifespan,
)


app.include_router(
    markets_router,
    prefix="/api/v1",
    tags=["Markets"],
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
    }