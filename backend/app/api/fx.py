import httpx

from fastapi import APIRouter, HTTPException

from app.models.fx import FxRates
from app.services.fx_service import fx_service


router = APIRouter()


@router.get(
    "/fx",
    response_model=FxRates,
)
async def get_fx_rates() -> FxRates:
    try:
        return await fx_service.get_usd_rates()

    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=502,
            detail=f"FX provider error: {exc}",
        ) from exc