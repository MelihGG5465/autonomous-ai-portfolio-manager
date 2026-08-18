import httpx

from app.models.fx import FxRates


FRANKFURTER_BASE_URL = "https://api.frankfurter.dev"


class FxService:
    async def get_usd_rates(self) -> FxRates:
        async with httpx.AsyncClient(
            base_url=FRANKFURTER_BASE_URL,
            timeout=10.0,
        ) as client:

            response = await client.get(
                "/v2/rates",
                params={
                    "base": "USD",
                    "quotes": "EUR,TRY",
                },
            )

            response.raise_for_status()

            data = response.json()

            rates = {
                "USD": 1.0,
            }

            rate_date = ""

            for item in data:
                quote = item["quote"]
                rate = float(item["rate"])

                rates[quote] = rate

                if not rate_date:
                    rate_date = item["date"]

            return FxRates(
                base="USD",
                date=rate_date,
                rates=rates,
            )


fx_service = FxService()