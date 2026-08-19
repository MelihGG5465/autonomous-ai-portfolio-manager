from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api.fx import (
    router as fx_router,
)

from app.api.market_history import (
    router as market_history_router,
)

from app.api.markets import (
    router as markets_router,
)

from app.api.paper_trading import (
    router as paper_trading_router,
)

from app.api.technical_analysis import (
    router as technical_analysis_router,
)

from app.db.database import (
    close_database,
    init_database,
)

from app.services.market_history_service import (
    market_history_service,
)

from app.services.market_price_service import (
    market_price_service,
)

from app.services.market_scanner_service import (
    market_scanner_service,
)

from app.services.paper_trading_service import (
    paper_trading_service,
)


# =========================================================
# LIFESPAN
# =========================================================

@asynccontextmanager
async def lifespan(
    app: FastAPI,
):
    # -----------------------------------------------------
    # Startup
    # -----------------------------------------------------

    await init_database()

    await paper_trading_service.initialize()

    yield

    # -----------------------------------------------------
    # Shutdown
    # -----------------------------------------------------

    await market_scanner_service.close()

    await market_history_service.close()

    await market_price_service.close()

    await close_database()


# =========================================================
# APP
# =========================================================

app = FastAPI(
    title=(
        "Autonomous AI Portfolio Manager API"
    ),

    description=(
        "Backend API for market scanning, "
        "historical market data, "
        "technical analysis, "
        "persistent paper trading, "
        "FX conversion, "
        "portfolio management and "
        "autonomous AI trading."
    ),

    version="0.7.0",

    lifespan=lifespan,
)


# =========================================================
# ROUTERS
# =========================================================

app.include_router(
    markets_router,

    prefix="/api/v1",

    tags=[
        "Markets",
    ],
)


app.include_router(
    market_history_router,

    prefix="/api/v1",

    tags=[
        "Market History",
    ],
)


app.include_router(
    technical_analysis_router,

    prefix="/api/v1",

    tags=[
        "Technical Analysis",
    ],
)


app.include_router(
    paper_trading_router,

    prefix="/api/v1",

    tags=[
        "Paper Trading",
    ],
)


app.include_router(
    fx_router,

    prefix="/api/v1",

    tags=[
        "FX",
    ],
)


# =========================================================
# HEALTH
# =========================================================

@app.get(
    "/health",
)
async def health():
    return {
        "status": "ok",

        "service": (
            "ai-portfolio-manager-backend"
        ),

        "version": "0.7.0",
    }