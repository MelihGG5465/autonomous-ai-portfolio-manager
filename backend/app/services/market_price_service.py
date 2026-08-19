import httpx


BINANCE_BASE_URL = (
    "https://data-api.binance.vision"
)


class MarketPriceService:
    def __init__(
        self,
    ) -> None:
        self.client = httpx.AsyncClient(
            base_url=BINANCE_BASE_URL,
            timeout=15.0,
        )

    async def close(
        self,
    ) -> None:
        await self.client.aclose()

    async def get_price(
        self,
        pair: str,
    ) -> float:
        response = await self.client.get(
            "/api/v3/ticker/price",
            params={
                "symbol": pair.upper(),
            },
        )

        response.raise_for_status()

        data = response.json()

        price = float(
            data["price"]
        )

        if price <= 0:
            raise ValueError(
                "Invalid market price."
            )

        return price


market_price_service = (
    MarketPriceService()
)