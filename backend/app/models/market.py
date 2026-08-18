from pydantic import BaseModel


class MarketAsset(BaseModel):
    symbol: str
    pair: str
    name: str

    price: float
    change_24h: float

    high_24h: float
    low_24h: float

    volume_24h: float
    quote_volume_24h: float