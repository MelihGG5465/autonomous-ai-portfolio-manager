import httpx

from app.models.market_candle import MarketCandle


BINANCE_BASE_URL = "https://data-api.binance.vision"


class MarketHistoryService:
    def __init__(self) -> None:
        self.client = httpx.AsyncClient(
            base_url=BINANCE_BASE_URL,
            timeout=20.0,
        )

    async def close(self) -> None:
        await self.client.aclose()

    async def get_candles(
        self,
        pair: str,
        interval: str,
        limit: int,
    ) -> list[MarketCandle]:
        response = await self.client.get(
            "/api/v3/klines",
            params={
                "symbol": pair.upper(),
                "interval": interval,
                "limit": limit,
            },
        )

        response.raise_for_status()

        raw_candles = response.json()

        candles: list[MarketCandle] = []

        for item in raw_candles:
            candles.append(
                MarketCandle(
                    open_time=int(item[0]),
                    open=float(item[1]),
                    high=float(item[2]),
                    low=float(item[3]),
                    close=float(item[4]),
                    volume=float(item[5]),
                    close_time=int(item[6]),
                    quote_volume=float(item[7]),
                    trades=int(item[8]),
                )
            )

        return candles


market_history_service = MarketHistoryService()