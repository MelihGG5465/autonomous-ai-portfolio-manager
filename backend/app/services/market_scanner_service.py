import asyncio

import httpx

from app.models.market import MarketAsset
from app.services.coin_name_service import coin_name_service


BINANCE_BASE_URL = "https://data-api.binance.vision"

DEFAULT_MIN_QUOTE_VOLUME = 5_000_000.0
DEFAULT_LIMIT = 200


# ---------------------------------------------------------
# Stablecoin / fiat-benzeri varlıklar
# ---------------------------------------------------------

EXCLUDED_BASE_ASSETS = {
    # USD stablecoins
    "USDT",
    "USDC",
    "FDUSD",
    "TUSD",
    "USDP",
    "DAI",
    "BUSD",
    "USD1",
    "USDS",
    "PYUSD",
    "GUSD",
    "XUSD",

    # EUR stablecoins
    "EURC",
    "EURI",
    "AEUR",

    # Fiat-like
    "EUR",
    "TRY",
    "GBP",
    "AUD",
    "BRL",

    # Wrapped duplicates
    "WBTC",
    "WETH",
}


# ---------------------------------------------------------
# Leveraged token suffixleri
# ---------------------------------------------------------

LEVERAGED_SUFFIXES = (
    "UP",
    "DOWN",
    "BULL",
    "BEAR",
)


# ---------------------------------------------------------
# Coin isminde bunlar varsa yatırım evreninden çıkar
# ---------------------------------------------------------

EXCLUDED_NAME_KEYWORDS = (
    "tokenized stock",
    "tokenized equity",
    "stock token",
    "bstocks",
    "leveraged token",
    "leveraged etf",
)


class MarketScannerService:
    def __init__(self) -> None:
        self.client = httpx.AsyncClient(
            base_url=BINANCE_BASE_URL,
            timeout=20.0,
        )

    async def close(self) -> None:
        await self.client.aclose()

    # -----------------------------------------------------
    # Symbol bazlı filtre
    # -----------------------------------------------------

    def _is_excluded_symbol(
        self,
        base_asset: str,
    ) -> bool:

        base_asset = base_asset.upper()

        if base_asset in EXCLUDED_BASE_ASSETS:
            return True

        if any(
            base_asset.endswith(suffix)
            for suffix in LEVERAGED_SUFFIXES
        ):
            return True

        return False

    # -----------------------------------------------------
    # Name bazlı filtre
    # -----------------------------------------------------

    def _is_excluded_name(
        self,
        name: str,
    ) -> bool:

        normalized_name = name.lower().strip()

        return any(
            keyword in normalized_name
            for keyword in EXCLUDED_NAME_KEYWORDS
        )

    # -----------------------------------------------------
    # Ana scanner
    # -----------------------------------------------------

    async def get_markets(
        self,
        min_quote_volume: float = DEFAULT_MIN_QUOTE_VOLUME,
        limit: int = DEFAULT_LIMIT,
    ) -> list[MarketAsset]:

        exchange_info_response, tickers_response = (
            await asyncio.gather(
                self.client.get(
                    "/api/v3/exchangeInfo",
                ),
                self.client.get(
                    "/api/v3/ticker/24hr",
                ),
            )
        )

        exchange_info_response.raise_for_status()
        tickers_response.raise_for_status()

        exchange_info = exchange_info_response.json()
        ticker_data = tickers_response.json()

        # -------------------------------------------------
        # Ticker lookup map
        # -------------------------------------------------

        ticker_by_symbol = {
            ticker["symbol"]: ticker
            for ticker in ticker_data
            if "symbol" in ticker
        }

        # -------------------------------------------------
        # Coin isimleri
        # -------------------------------------------------

        name_map = await coin_name_service.get_name_map()

        markets: list[MarketAsset] = []

        # -------------------------------------------------
        # Binance marketlerini tara
        # -------------------------------------------------

        for symbol_info in exchange_info.get(
            "symbols",
            [],
        ):

            pair = symbol_info.get("symbol")
            base_asset = symbol_info.get("baseAsset")
            quote_asset = symbol_info.get("quoteAsset")
            status = symbol_info.get("status")

            if (
                not pair
                or not base_asset
                or not quote_asset
            ):
                continue

            # ---------------------------------------------
            # Sadece aktif market
            # ---------------------------------------------

            if status != "TRADING":
                continue

            # ---------------------------------------------
            # Şimdilik yalnızca USDT quote
            # ---------------------------------------------

            if quote_asset != "USDT":
                continue

            # ---------------------------------------------
            # Spot market kontrolü
            # ---------------------------------------------

            if (
                symbol_info.get(
                    "isSpotTradingAllowed",
                )
                is False
            ):
                continue

            permissions = symbol_info.get(
                "permissions",
                [],
            )

            if (
                permissions
                and "SPOT" not in permissions
            ):
                continue

            # ---------------------------------------------
            # Stablecoin / fiat / wrapped / leveraged
            # ---------------------------------------------

            if self._is_excluded_symbol(
                base_asset,
            ):
                continue

            # ---------------------------------------------
            # Ticker verisini bul
            # ---------------------------------------------

            ticker = ticker_by_symbol.get(
                pair,
            )

            if ticker is None:
                continue

            # ---------------------------------------------
            # Sayısal verileri parse et
            # ---------------------------------------------

            try:
                price = float(
                    ticker["lastPrice"]
                )

                change_24h = float(
                    ticker["priceChangePercent"]
                )

                high_24h = float(
                    ticker["highPrice"]
                )

                low_24h = float(
                    ticker["lowPrice"]
                )

                volume_24h = float(
                    ticker["volume"]
                )

                quote_volume_24h = float(
                    ticker["quoteVolume"]
                )

            except (
                KeyError,
                TypeError,
                ValueError,
            ):
                continue

            # ---------------------------------------------
            # Geçersiz fiyat
            # ---------------------------------------------

            if price <= 0:
                continue

            # ---------------------------------------------
            # Minimum likidite
            # ---------------------------------------------

            if (
                quote_volume_24h
                < min_quote_volume
            ):
                continue

            # ---------------------------------------------
            # Coin adı
            # ---------------------------------------------

            name = name_map.get(
                base_asset,
                base_asset,
            )

            # ---------------------------------------------
            # Tokenized stock vb. filtre
            # ---------------------------------------------

            if self._is_excluded_name(
                name,
            ):
                continue

            # ---------------------------------------------
            # Market kabul edildi
            # ---------------------------------------------

            markets.append(
                MarketAsset(
                    symbol=base_asset,
                    pair=pair,
                    name=name,
                    price=price,
                    change_24h=change_24h,
                    high_24h=high_24h,
                    low_24h=low_24h,
                    volume_24h=volume_24h,
                    quote_volume_24h=quote_volume_24h,
                )
            )

        # -------------------------------------------------
        # En yüksek hacim en üstte
        # -------------------------------------------------

        markets.sort(
            key=lambda market: (
                market.quote_volume_24h
            ),
            reverse=True,
        )

        return markets[:limit]


market_scanner_service = MarketScannerService()