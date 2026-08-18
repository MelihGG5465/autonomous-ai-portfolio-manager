from pydantic import BaseModel


class MarketCandle(BaseModel):
    open_time: int
    close_time: int

    open: float
    high: float
    low: float
    close: float

    volume: float
    quote_volume: float

    trades: int