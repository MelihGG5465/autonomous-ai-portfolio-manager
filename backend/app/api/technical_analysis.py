from typing import Literal

import httpx

from fastapi import (
    APIRouter,
    HTTPException,
    Path,
    Query,
)

from app.models.technical_analysis import (
    TechnicalAnalysisResult,
)

from app.services.market_history_service import (
    market_history_service,
)

from app.services.technical_analysis_service import (
    technical_analysis_service,
)


router = APIRouter()


SupportedInterval = Literal[
    "15m",
    "1h",
    "4h",
    "1d",
]


@router.get(
    "/markets/{pair}/technical-analysis",
    response_model=TechnicalAnalysisResult,
)
async def get_technical_analysis(
    pair: str = Path(
        ...,
        pattern=r"^[A-Za-z0-9]{3,30}$",
    ),

    interval: SupportedInterval = Query(
        default="1h",
    ),

    limit: int = Query(
        default=200,
        ge=60,
        le=500,
    ),
) -> TechnicalAnalysisResult:
    try:
        candles = (
            await market_history_service.get_candles(
                pair=pair,
                interval=interval,
                limit=limit,
            )
        )

        return technical_analysis_service.analyze(
            pair=pair,
            interval=interval,
            candles=candles,
        )

    except ValueError as exc:
        raise HTTPException(
            status_code=400,
            detail=str(
                exc,
            ),
        ) from exc

    except httpx.HTTPStatusError as exc:
        if exc.response.status_code == 400:
            raise HTTPException(
                status_code=400,
                detail=(
                    f"Invalid market pair: {pair}"
                ),
            ) from exc

        raise HTTPException(
            status_code=502,
            detail=(
                "Market data provider error: "
                f"{exc}"
            ),
        ) from exc

    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=502,
            detail=(
                "Market data provider error: "
                f"{exc}"
            ),
        ) from exc