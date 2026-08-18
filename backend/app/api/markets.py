import httpx

from fastapi import APIRouter, HTTPException, Query

from app.models.market import MarketAsset
from app.services.market_scanner_service import (
    DEFAULT_LIMIT,
    DEFAULT_MIN_QUOTE_VOLUME,
    market_scanner_service,
)


router = APIRouter()


@router.get(
    "/markets",
    response_model=list[MarketAsset],
)
async def get_markets(
    min_quote_volume: float = Query(
        default=DEFAULT_MIN_QUOTE_VOLUME,
        ge=0,
    ),
    limit: int = Query(
        default=DEFAULT_LIMIT,
        ge=1,
        le=500,
    ),
) -> list[MarketAsset]:
    try:
        return await market_scanner_service.get_markets(
            min_quote_volume=min_quote_volume,
            limit=limit,
        )

    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=502,
            detail=(
                "Market data provider error: "
                f"{exc}"
            ),
        ) from exc