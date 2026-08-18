import asyncio

import httpx

from app.models.market import MarketAsset


BINANCE_BASE_URL = "https://data-api.binance.vision"

TRACKED_ASSETS = {
    "BTCUSDT": {
        "symbol": "BTC",
        "name": "Bitcoin",
    },
    "ETHUSDT": {
        "symbol": "ETH",
        "name": "Ethereum",
    },
    "SOLUSDT": {
        "symbol": "SOL",
        "name": "Solana",
    },
    "BNBUSDT": {
        "symbol": "BNB",
        "name": "BNB",
    },
}


class BinanceMarketService:
    def __init__(self) -> None:
        self.client = httpx.AsyncClient(
            base_url=BINANCE_BASE_URL,
            timeout=10.0,
        )

    async def close(self) -> None:
        await self.client.aclose()

    async def _fetch_asset(
        self,
        pair: str,
        metadata: dict,
    ) -> MarketAsset:
        response = await self.client.get(
            "/api/v3/ticker/24hr",
            params={
                "symbol": pair,
            },
        )

        response.raise_for_status()

        data = response.json()

        return MarketAsset(
            symbol=metadata["symbol"],
            pair=pair,
            name=metadata["name"],
            price=float(data["lastPrice"]),
            change_24h=float(data["priceChangePercent"]),
            high_24h=float(data["highPrice"]),
            low_24h=float(data["lowPrice"]),
            volume_24h=float(data["volume"]),
            quote_volume_24h=float(data["quoteVolume"]),
        )

    async def get_markets(self) -> list[MarketAsset]:
        tasks = [
            self._fetch_asset(pair, metadata)
            for pair, metadata in TRACKED_ASSETS.items()
        ]

        results = await asyncio.gather(*tasks)

        return list(results)


binance_market_service = BinanceMarketService()