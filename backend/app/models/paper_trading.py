from typing import Literal

from pydantic import BaseModel, Field


PaperSide = Literal[
    "BUY",
    "SELL",
]

PaperAmountType = Literal[
    "QUOTE",
    "BASE",
]


class PaperMarketOrderRequest(BaseModel):
    pair: str = Field(
        min_length=3,
        max_length=30,
        pattern=r"^[A-Za-z0-9]+$",
    )

    side: PaperSide

    amount: float = Field(
        gt=0,
    )

    amount_type: PaperAmountType = "QUOTE"


class PaperPosition(BaseModel):
    pair: str

    quantity: float

    average_entry_price: float

    current_price: float

    market_value: float

    unrealized_pnl: float

    unrealized_pnl_percent: float


class PaperTrade(BaseModel):
    id: int

    timestamp: int

    pair: str

    side: PaperSide

    quantity: float

    market_price: float

    execution_price: float

    notional: float

    fee: float

    realized_pnl: float


class PaperAccount(BaseModel):
    starting_cash: float

    cash: float

    positions_value: float

    equity: float

    realized_pnl: float

    unrealized_pnl: float

    total_pnl: float

    total_pnl_percent: float

    total_fees: float

    positions: list[PaperPosition]


class PaperResetResponse(BaseModel):
    status: str

    starting_cash: float