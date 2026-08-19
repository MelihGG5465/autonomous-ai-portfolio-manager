import httpx

from fastapi import (
    APIRouter,
    HTTPException,
)

from app.models.paper_trading import (
    PaperAccount,
    PaperMarketOrderRequest,
    PaperResetResponse,
    PaperTrade,
)

from app.services.paper_trading_service import (
    STARTING_CASH,
    paper_trading_service,
)


router = APIRouter()


# =========================================================
# ACCOUNT
# =========================================================

@router.get(
    "/paper/account",
    response_model=PaperAccount,
)
async def get_paper_account(
) -> PaperAccount:
    try:
        return (
            await paper_trading_service
            .get_account()
        )

    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=502,

            detail=(
                "Market price provider error: "
                f"{exc}"
            ),
        ) from exc


# =========================================================
# TRADES
# =========================================================

@router.get(
    "/paper/trades",
    response_model=list[PaperTrade],
)
async def get_paper_trades(
) -> list[PaperTrade]:
    return (
        await paper_trading_service
        .get_trades()
    )


# =========================================================
# MARKET ORDER
# =========================================================

@router.post(
    "/paper/orders/market",
    response_model=PaperTrade,
)
async def create_paper_market_order(
    order: PaperMarketOrderRequest,
) -> PaperTrade:
    try:
        return (
            await paper_trading_service
            .execute_market_order(
                order
            )
        )

    except ValueError as exc:
        raise HTTPException(
            status_code=400,

            detail=str(
                exc
            ),
        ) from exc

    except httpx.HTTPStatusError as exc:
        if (
            exc.response.status_code
            == 400
        ):
            raise HTTPException(
                status_code=400,

                detail=(
                    "Invalid market pair."
                ),
            ) from exc

        raise HTTPException(
            status_code=502,

            detail=(
                "Market price provider error: "
                f"{exc}"
            ),
        ) from exc

    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=502,

            detail=(
                "Market price provider error: "
                f"{exc}"
            ),
        ) from exc


# =========================================================
# RESET
# =========================================================

@router.post(
    "/paper/reset",
    response_model=PaperResetResponse,
)
async def reset_paper_account(
) -> PaperResetResponse:
    await paper_trading_service.reset()

    return PaperResetResponse(
        status="reset",

        starting_cash=float(
            STARTING_CASH
        ),
    )