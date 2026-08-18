import httpx

from fastapi import APIRouter, HTTPException

from app.models.market import MarketAsset
from app.services.binance_market_service import binance_market_service


router = APIRouter()


@router.get(
    "/markets",
    response_model=list[MarketAsset],
)
async def get_markets() -> list[MarketAsset]:
    try:
        return await binance_market_service.get_markets()

    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=502,
            detail=f"Market data provider error: {exc}",
        ) from exc