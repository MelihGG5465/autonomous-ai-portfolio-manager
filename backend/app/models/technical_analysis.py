from pydantic import BaseModel


class TechnicalAnalysisResult(BaseModel):
    pair: str
    interval: str

    last_price: float

    rsi: float

    ema_20: float
    ema_50: float

    macd: float
    macd_signal: float
    macd_histogram: float

    atr: float

    volatility: float
    momentum: float

    technical_score: float
    signal: str