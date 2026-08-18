from pydantic import BaseModel


class FxRates(BaseModel):
    base: str
    date: str
    rates: dict[str, float]