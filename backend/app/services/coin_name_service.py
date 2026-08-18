import asyncio
import time

import httpx


COINGECKO_BASE_URL = "https://api.coingecko.com/api/v3"

CACHE_TTL_SECONDS = 6 * 60 * 60


CANONICAL_NAMES = {
    "BTC": "Bitcoin",
    "ETH": "Ethereum",
    "BNB": "BNB",
    "SOL": "Solana",
    "XRP": "XRP",
    "ADA": "Cardano",
    "DOGE": "Dogecoin",
    "AVAX": "Avalanche",
    "DOT": "Polkadot",
    "LINK": "Chainlink",
    "LTC": "Litecoin",
    "BCH": "Bitcoin Cash",
    "TRX": "TRON",
    "ATOM": "Cosmos",
    "UNI": "Uniswap",
    "NEAR": "NEAR Protocol",
    "APT": "Aptos",
    "ARB": "Arbitrum",
    "OP": "Optimism",
    "FIL": "Filecoin",
    "ETC": "Ethereum Classic",
    "ICP": "Internet Computer",
    "AAVE": "Aave",
    "SUI": "Sui",
    "INJ": "Injective",
    "TIA": "Celestia",
    "SEI": "Sei",
    "PEPE": "Pepe",
    "SHIB": "Shiba Inu",
}


class CoinNameService:
    def __init__(self) -> None:
        self._names: dict[str, str] = {}
        self._expires_at = 0.0
        self._lock = asyncio.Lock()

    async def get_name_map(self) -> dict[str, str]:
        if self._names and time.time() < self._expires_at:
            return self._names

        async with self._lock:
            if self._names and time.time() < self._expires_at:
                return self._names

            await self._refresh()

            return self._names

    async def _refresh(self) -> None:
        names: dict[str, str] = {}

        try:
            async with httpx.AsyncClient(
                base_url=COINGECKO_BASE_URL,
                timeout=20.0,
            ) as client:
                response = await client.get(
                    "/coins/list",
                    params={
                        "include_platform": "false",
                    },
                )

                response.raise_for_status()

                data = response.json()

                for item in data:
                    symbol = str(
                        item.get("symbol", "")
                    ).strip().upper()

                    name = str(
                        item.get("name", "")
                    ).strip()

                    if not symbol or not name:
                        continue

                    # Duplicate symbol varsa ilk bulunanı kullan.
                    # Önemli coinlerde aşağıdaki canonical map override eder.
                    if symbol not in names:
                        names[symbol] = name

        except httpx.HTTPError:
            # CoinGecko geçici olarak erişilemezse
            # scanner'ın tamamının çökmesini istemiyoruz.
            names = {}

        names.update(CANONICAL_NAMES)

        self._names = names
        self._expires_at = (
            time.time() + CACHE_TTL_SECONDS
        )


coin_name_service = CoinNameService()