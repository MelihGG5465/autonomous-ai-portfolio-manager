from typing import Literal

import httpx

from fastapi import APIRouter, HTTPException, Path, Query

from app.models.market_candle import MarketCandle
from app.services.market_history_service import (
    market_history_service,
)


router = APIRouter()


SupportedInterval = Literal[
    "15m",
    "1h",
    "4h",
    "1d",
]


@router.get(
    "/markets/{pair}/candles",
    response_model=list[MarketCandle],
)
async def get_market_candles(
    pair: str = Path(
        ...,
        pattern=r"^[A-Za-z0-9]{3,30}$",
    ),
    interval: SupportedInterval = Query(
        default="1h",
    ),
    limit: int = Query(
        default=168,
        ge=20,
        le=500,
    ),
) -> list[MarketCandle]:
    try:
        return await market_history_service.get_candles(
            pair=pair,
            interval=interval,
            limit=limit,
        )

    except httpx.HTTPStatusError as exc:
        status_code = exc.response.status_code

        if status_code == 400:
            raise HTTPException(
                status_code=400,
                detail=(
                    f"Invalid market pair: {pair}"
                ),
            ) from exc

        raise HTTPException(
            status_code=502,
            detail=(
                "Market history provider error: "
                f"{exc}"
            ),
        ) from exc

    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=502,
            detail=(
                "Market history provider error: "
                f"{exc}"
            ),
        ) from exc