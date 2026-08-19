import math
from statistics import pstdev

from app.models.market_candle import MarketCandle
from app.models.technical_analysis import (
    TechnicalAnalysisResult,
)


class TechnicalAnalysisService:
    RSI_PERIOD = 14

    EMA_FAST = 20
    EMA_SLOW = 50

    MACD_FAST = 12
    MACD_SLOW = 26
    MACD_SIGNAL = 9

    ATR_PERIOD = 14

    VOLATILITY_PERIOD = 20

    MOMENTUM_PERIOD = 10

    MIN_REQUIRED_CANDLES = 60

    def analyze(
        self,
        pair: str,
        interval: str,
        candles: list[MarketCandle],
    ) -> TechnicalAnalysisResult:
        if len(candles) < self.MIN_REQUIRED_CANDLES:
            raise ValueError(
                f"At least {self.MIN_REQUIRED_CANDLES} candles "
                "are required for technical analysis."
            )

        closes = [
            candle.close
            for candle in candles
        ]

        highs = [
            candle.high
            for candle in candles
        ]

        lows = [
            candle.low
            for candle in candles
        ]

        last_price = closes[-1]

        # --------------------------------------------------
        # RSI
        # --------------------------------------------------

        rsi = self._calculate_rsi(
            closes=closes,
            period=self.RSI_PERIOD,
        )

        # --------------------------------------------------
        # EMA
        # --------------------------------------------------

        ema_20_series = self._ema_series(
            values=closes,
            period=self.EMA_FAST,
        )

        ema_50_series = self._ema_series(
            values=closes,
            period=self.EMA_SLOW,
        )

        ema_20 = ema_20_series[-1]
        ema_50 = ema_50_series[-1]

        # --------------------------------------------------
        # MACD
        # --------------------------------------------------

        (
            macd,
            macd_signal,
            macd_histogram,
        ) = self._calculate_macd(
            closes=closes,
        )

        # --------------------------------------------------
        # ATR
        # --------------------------------------------------

        atr = self._calculate_atr(
            highs=highs,
            lows=lows,
            closes=closes,
            period=self.ATR_PERIOD,
        )

        # --------------------------------------------------
        # Volatility
        # --------------------------------------------------

        volatility = self._calculate_volatility(
            closes=closes,
            period=self.VOLATILITY_PERIOD,
        )

        # --------------------------------------------------
        # Momentum
        # --------------------------------------------------

        momentum = self._calculate_momentum(
            closes=closes,
            period=self.MOMENTUM_PERIOD,
        )

        # --------------------------------------------------
        # Technical Score
        # --------------------------------------------------

        technical_score = self._calculate_score(
            rsi=rsi,
            ema_20=ema_20,
            ema_50=ema_50,
            macd=macd,
            macd_signal=macd_signal,
            momentum=momentum,
        )

        signal = self._score_to_signal(
            technical_score,
        )

        return TechnicalAnalysisResult(
            pair=pair.upper(),
            interval=interval,

            last_price=round(
                last_price,
                10,
            ),

            rsi=round(
                rsi,
                2,
            ),

            ema_20=round(
                ema_20,
                10,
            ),

            ema_50=round(
                ema_50,
                10,
            ),

            macd=round(
                macd,
                10,
            ),

            macd_signal=round(
                macd_signal,
                10,
            ),

            macd_histogram=round(
                macd_histogram,
                10,
            ),

            atr=round(
                atr,
                10,
            ),

            volatility=round(
                volatility,
                4,
            ),

            momentum=round(
                momentum,
                4,
            ),

            technical_score=round(
                technical_score,
                2,
            ),

            signal=signal,
        )

    # ======================================================
    # EMA
    # ======================================================

    def _ema_series(
        self,
        values: list[float],
        period: int,
    ) -> list[float]:
        if not values:
            raise ValueError(
                "EMA requires at least one value."
            )

        multiplier = 2 / (
            period + 1
        )

        ema_values = [
            values[0]
        ]

        for value in values[1:]:
            previous_ema = ema_values[-1]

            current_ema = (
                value * multiplier
                + previous_ema
                * (
                    1 - multiplier
                )
            )

            ema_values.append(
                current_ema
            )

        return ema_values

    # ======================================================
    # RSI - Wilder smoothing
    # ======================================================

    def _calculate_rsi(
        self,
        closes: list[float],
        period: int,
    ) -> float:
        if len(closes) <= period:
            raise ValueError(
                "Not enough candles for RSI."
            )

        changes = [
            closes[index]
            - closes[index - 1]
            for index in range(
                1,
                len(closes),
            )
        ]

        gains = [
            max(
                change,
                0,
            )
            for change in changes
        ]

        losses = [
            abs(
                min(
                    change,
                    0,
                )
            )
            for change in changes
        ]

        average_gain = sum(
            gains[:period]
        ) / period

        average_loss = sum(
            losses[:period]
        ) / period

        for index in range(
            period,
            len(changes),
        ):
            average_gain = (
                (
                    average_gain
                    * (
                        period - 1
                    )
                )
                + gains[index]
            ) / period

            average_loss = (
                (
                    average_loss
                    * (
                        period - 1
                    )
                )
                + losses[index]
            ) / period

        if average_loss == 0:
            return 100.0

        relative_strength = (
            average_gain
            / average_loss
        )

        rsi = 100 - (
            100
            / (
                1
                + relative_strength
            )
        )

        return rsi

    # ======================================================
    # MACD
    # ======================================================

    def _calculate_macd(
        self,
        closes: list[float],
    ) -> tuple[
        float,
        float,
        float,
    ]:
        fast_ema = self._ema_series(
            values=closes,
            period=self.MACD_FAST,
        )

        slow_ema = self._ema_series(
            values=closes,
            period=self.MACD_SLOW,
        )

        macd_series = [
            fast - slow
            for fast, slow in zip(
                fast_ema,
                slow_ema,
            )
        ]

        signal_series = self._ema_series(
            values=macd_series,
            period=self.MACD_SIGNAL,
        )

        macd = macd_series[-1]

        signal = signal_series[-1]

        histogram = (
            macd - signal
        )

        return (
            macd,
            signal,
            histogram,
        )

    # ======================================================
    # ATR - Wilder smoothing
    # ======================================================

    def _calculate_atr(
        self,
        highs: list[float],
        lows: list[float],
        closes: list[float],
        period: int,
    ) -> float:
        true_ranges: list[float] = []

        for index in range(
            1,
            len(closes),
        ):
            current_high = highs[index]
            current_low = lows[index]

            previous_close = closes[
                index - 1
            ]

            true_range = max(
                current_high
                - current_low,

                abs(
                    current_high
                    - previous_close
                ),

                abs(
                    current_low
                    - previous_close
                ),
            )

            true_ranges.append(
                true_range
            )

        if len(
            true_ranges
        ) < period:
            raise ValueError(
                "Not enough candles for ATR."
            )

        atr = sum(
            true_ranges[:period]
        ) / period

        for true_range in true_ranges[
            period:
        ]:
            atr = (
                (
                    atr
                    * (
                        period - 1
                    )
                )
                + true_range
            ) / period

        return atr

    # ======================================================
    # Volatility
    # ======================================================

    def _calculate_volatility(
        self,
        closes: list[float],
        period: int,
    ) -> float:
        relevant_closes = closes[
            -(period + 1):
        ]

        log_returns: list[float] = []

        for index in range(
            1,
            len(
                relevant_closes
            ),
        ):
            previous_close = (
                relevant_closes[
                    index - 1
                ]
            )

            current_close = (
                relevant_closes[
                    index
                ]
            )

            if (
                previous_close <= 0
                or current_close <= 0
            ):
                continue

            log_return = math.log(
                current_close
                / previous_close
            )

            log_returns.append(
                log_return
            )

        if len(
            log_returns
        ) < 2:
            return 0.0

        volatility = (
            pstdev(
                log_returns
            )
            * 100
        )

        return volatility

    # ======================================================
    # Momentum
    # ======================================================

    def _calculate_momentum(
        self,
        closes: list[float],
        period: int,
    ) -> float:
        if len(
            closes
        ) <= period:
            return 0.0

        old_price = closes[
            -(period + 1)
        ]

        current_price = closes[-1]

        if old_price == 0:
            return 0.0

        momentum = (
            (
                current_price
                - old_price
            )
            / old_price
        ) * 100

        return momentum

    # ======================================================
    # Technical Score
    # ======================================================

    def _calculate_score(
        self,
        rsi: float,
        ema_20: float,
        ema_50: float,
        macd: float,
        macd_signal: float,
        momentum: float,
    ) -> float:
        score = 50.0

        # --------------------------------------------------
        # EMA trend
        # Weight: +/- 15
        # --------------------------------------------------

        if ema_20 > ema_50:
            score += 15
        else:
            score -= 15

        # --------------------------------------------------
        # MACD
        # Weight: +/- 15
        # --------------------------------------------------

        if macd > macd_signal:
            score += 15
        else:
            score -= 15

        # --------------------------------------------------
        # RSI
        # Weight: max +/- 10
        # --------------------------------------------------

        if 50 <= rsi < 70:
            score += 10

        elif 30 < rsi < 50:
            score -= 5

        elif rsi <= 30:
            # Oversold.
            score += 5

        elif rsi >= 70:
            # Overbought.
            score -= 10

        # --------------------------------------------------
        # Momentum
        # Weight: max +/- 10
        # --------------------------------------------------

        momentum_component = max(
            -10,
            min(
                10,
                momentum * 2,
            ),
        )

        score += momentum_component

        return max(
            0,
            min(
                100,
                score,
            ),
        )

    # ======================================================
    # Signal
    # ======================================================

    def _score_to_signal(
        self,
        score: float,
    ) -> str:
        if score >= 65:
            return "BUY"

        if score <= 35:
            return "SELL"

        return "HOLD"


technical_analysis_service = (
    TechnicalAnalysisService()
)