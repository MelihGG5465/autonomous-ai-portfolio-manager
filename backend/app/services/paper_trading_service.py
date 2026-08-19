import asyncio
import time

from decimal import Decimal

from sqlalchemy import (
    delete,
    select,
)

from app.db.database import (
    AsyncSessionLocal,
)

from app.db.models import (
    PaperAccountEntity,
    PaperPositionEntity,
    PaperTradeEntity,
)

from app.models.paper_trading import (
    PaperAccount,
    PaperMarketOrderRequest,
    PaperPosition,
    PaperTrade,
)

from app.services.market_price_service import (
    market_price_service,
)


# =========================================================
# CONFIG
# =========================================================

STARTING_CASH = Decimal(
    "10000"
)

TRADING_FEE_RATE = Decimal(
    "0.001"
)

SLIPPAGE_RATE = Decimal(
    "0.0005"
)

ACCOUNT_ID = 1

MINIMUM_QUANTITY = Decimal(
    "0.000000000001"
)


# =========================================================
# SERVICE
# =========================================================

class PaperTradingService:
    def __init__(
        self,
    ) -> None:
        self._lock = asyncio.Lock()

    # =====================================================
    # HELPERS
    # =====================================================

    def _decimal(
        self,
        value,
    ) -> Decimal:
        if isinstance(
            value,
            Decimal,
        ):
            return value

        return Decimal(
            str(
                value
            )
        )

    async def _get_or_create_account(
        self,
        session,
    ) -> PaperAccountEntity:
        result = await session.execute(
            select(
                PaperAccountEntity
            ).where(
                PaperAccountEntity.id
                == ACCOUNT_ID
            )
        )

        account = (
            result
            .scalar_one_or_none()
        )

        if account is not None:
            return account

        account = PaperAccountEntity(
            id=ACCOUNT_ID,

            starting_cash=(
                STARTING_CASH
            ),

            cash=(
                STARTING_CASH
            ),

            realized_pnl=Decimal(
                "0"
            ),

            total_fees=Decimal(
                "0"
            ),
        )

        session.add(
            account
        )

        await session.flush()

        return account

    # =====================================================
    # INITIALIZE
    # =====================================================

    async def initialize(
        self,
    ) -> None:
        async with AsyncSessionLocal() as session:
            await self._get_or_create_account(
                session
            )

            await session.commit()

    # =====================================================
    # RESET
    # =====================================================

    async def reset(
        self,
    ) -> None:
        async with self._lock:
            async with AsyncSessionLocal() as session:
                await session.execute(
                    delete(
                        PaperTradeEntity
                    )
                )

                await session.execute(
                    delete(
                        PaperPositionEntity
                    )
                )

                await session.execute(
                    delete(
                        PaperAccountEntity
                    )
                )

                account = PaperAccountEntity(
                    id=ACCOUNT_ID,

                    starting_cash=(
                        STARTING_CASH
                    ),

                    cash=(
                        STARTING_CASH
                    ),

                    realized_pnl=Decimal(
                        "0"
                    ),

                    total_fees=Decimal(
                        "0"
                    ),
                )

                session.add(
                    account
                )

                await session.commit()

    # =====================================================
    # EXECUTE MARKET ORDER
    # =====================================================

    async def execute_market_order(
        self,
        order: PaperMarketOrderRequest,
    ) -> PaperTrade:
        async with self._lock:
            pair = (
                order
                .pair
                .upper()
            )

            market_price_float = (
                await market_price_service
                .get_price(
                    pair
                )
            )

            market_price = Decimal(
                str(
                    market_price_float
                )
            )

            amount = Decimal(
                str(
                    order.amount
                )
            )

            async with AsyncSessionLocal() as session:
                account = (
                    await self
                    ._get_or_create_account(
                        session
                    )
                )

                if order.side == "BUY":
                    trade = await self._execute_buy(
                        session=session,

                        account=account,

                        pair=pair,

                        market_price=market_price,

                        amount=amount,

                        amount_type=(
                            order.amount_type
                        ),
                    )

                else:
                    trade = await self._execute_sell(
                        session=session,

                        account=account,

                        pair=pair,

                        market_price=market_price,

                        amount=amount,

                        amount_type=(
                            order.amount_type
                        ),
                    )

                await session.commit()

                return trade

    # =====================================================
    # BUY
    # =====================================================

    async def _execute_buy(
        self,
        session,
        account: PaperAccountEntity,
        pair: str,
        market_price: Decimal,
        amount: Decimal,
        amount_type: str,
    ) -> PaperTrade:
        execution_price = (
            market_price
            * (
                Decimal("1")
                + SLIPPAGE_RATE
            )
        )

        if amount_type == "QUOTE":
            notional = amount

            quantity = (
                notional
                / execution_price
            )

        else:
            quantity = amount

            notional = (
                quantity
                * execution_price
            )

        fee = (
            notional
            * TRADING_FEE_RATE
        )

        total_cost = (
            notional
            + fee
        )

        account_cash = self._decimal(
            account.cash
        )

        if total_cost > account_cash:
            raise ValueError(
                (
                    "Insufficient paper cash. "
                    f"Required: "
                    f"{float(total_cost):.2f} USDT, "
                    f"Available: "
                    f"{float(account_cash):.2f} USDT"
                )
            )

        # -------------------------------------------------
        # Update cash
        # -------------------------------------------------

        account.cash = (
            account_cash
            - total_cost
        )

        # -------------------------------------------------
        # Position
        # -------------------------------------------------

        result = await session.execute(
            select(
                PaperPositionEntity
            ).where(
                PaperPositionEntity.pair
                == pair
            )
        )

        position = (
            result
            .scalar_one_or_none()
        )

        effective_entry_price = (
            total_cost
            / quantity
        )

        if position is None:
            position = PaperPositionEntity(
                pair=pair,

                quantity=quantity,

                average_entry_price=(
                    effective_entry_price
                ),
            )

            session.add(
                position
            )

        else:
            old_quantity = self._decimal(
                position.quantity
            )

            old_average_entry = self._decimal(
                position.average_entry_price
            )

            old_cost_basis = (
                old_quantity
                * old_average_entry
            )

            new_cost_basis = (
                total_cost
            )

            new_quantity = (
                old_quantity
                + quantity
            )

            new_average_entry = (
                old_cost_basis
                + new_cost_basis
            ) / new_quantity

            position.quantity = (
                new_quantity
            )

            position.average_entry_price = (
                new_average_entry
            )

        # -------------------------------------------------
        # Total fees
        # -------------------------------------------------

        account.total_fees = (
            self._decimal(
                account.total_fees
            )
            + fee
        )

        # -------------------------------------------------
        # Trade
        # -------------------------------------------------

        trade_entity = PaperTradeEntity(
            timestamp=int(
                time.time()
                * 1000
            ),

            pair=pair,

            side="BUY",

            quantity=quantity,

            market_price=market_price,

            execution_price=execution_price,

            notional=notional,

            fee=fee,

            realized_pnl=Decimal(
                "0"
            ),
        )

        session.add(
            trade_entity
        )

        await session.flush()

        return self._trade_entity_to_model(
            trade_entity
        )

    # =====================================================
    # SELL
    # =====================================================

    async def _execute_sell(
        self,
        session,
        account: PaperAccountEntity,
        pair: str,
        market_price: Decimal,
        amount: Decimal,
        amount_type: str,
    ) -> PaperTrade:
        result = await session.execute(
            select(
                PaperPositionEntity
            ).where(
                PaperPositionEntity.pair
                == pair
            )
        )

        position = (
            result
            .scalar_one_or_none()
        )

        if position is None:
            raise ValueError(
                (
                    "No paper position exists "
                    f"for {pair}."
                )
            )

        execution_price = (
            market_price
            * (
                Decimal("1")
                - SLIPPAGE_RATE
            )
        )

        position_quantity = (
            self._decimal(
                position.quantity
            )
        )

        if amount_type == "BASE":
            quantity = amount

        else:
            quantity = (
                amount
                / execution_price
            )

        if quantity > position_quantity:
            raise ValueError(
                (
                    "Insufficient paper position. "
                    f"Available quantity: "
                    f"{float(position_quantity):.10f}"
                )
            )

        notional = (
            quantity
            * execution_price
        )

        fee = (
            notional
            * TRADING_FEE_RATE
        )

        proceeds = (
            notional
            - fee
        )

        average_entry_price = (
            self._decimal(
                position
                .average_entry_price
            )
        )

        allocated_cost_basis = (
            average_entry_price
            * quantity
        )

        realized_pnl = (
            proceeds
            - allocated_cost_basis
        )

        # -------------------------------------------------
        # Account
        # -------------------------------------------------

        account.cash = (
            self._decimal(
                account.cash
            )
            + proceeds
        )

        account.realized_pnl = (
            self._decimal(
                account.realized_pnl
            )
            + realized_pnl
        )

        account.total_fees = (
            self._decimal(
                account.total_fees
            )
            + fee
        )

        # -------------------------------------------------
        # Position
        # -------------------------------------------------

        remaining_quantity = (
            position_quantity
            - quantity
        )

        if (
            remaining_quantity
            <= MINIMUM_QUANTITY
        ):
            await session.delete(
                position
            )

        else:
            position.quantity = (
                remaining_quantity
            )

        # -------------------------------------------------
        # Trade
        # -------------------------------------------------

        trade_entity = PaperTradeEntity(
            timestamp=int(
                time.time()
                * 1000
            ),

            pair=pair,

            side="SELL",

            quantity=quantity,

            market_price=market_price,

            execution_price=execution_price,

            notional=notional,

            fee=fee,

            realized_pnl=realized_pnl,
        )

        session.add(
            trade_entity
        )

        await session.flush()

        return self._trade_entity_to_model(
            trade_entity
        )

    # =====================================================
    # ACCOUNT
    # =====================================================

    async def get_account(
        self,
    ) -> PaperAccount:
        async with AsyncSessionLocal() as session:
            account = (
                await self
                ._get_or_create_account(
                    session
                )
            )

            await session.commit()

            result = await session.execute(
                select(
                    PaperPositionEntity
                ).order_by(
                    PaperPositionEntity.pair
                )
            )

            database_positions = (
                result
                .scalars()
                .all()
            )

            positions: list[
                PaperPosition
            ] = []

            positions_value = Decimal(
                "0"
            )

            unrealized_pnl = Decimal(
                "0"
            )

            for position in database_positions:
                pair = (
                    position.pair
                )

                current_price_float = (
                    await market_price_service
                    .get_price(
                        pair
                    )
                )

                current_price = Decimal(
                    str(
                        current_price_float
                    )
                )

                quantity = (
                    self._decimal(
                        position.quantity
                    )
                )

                average_entry_price = (
                    self._decimal(
                        position
                        .average_entry_price
                    )
                )

                market_value = (
                    quantity
                    * current_price
                )

                cost_basis = (
                    quantity
                    * average_entry_price
                )

                position_unrealized = (
                    market_value
                    - cost_basis
                )

                if cost_basis > 0:
                    unrealized_percent = (
                        position_unrealized
                        / cost_basis
                    ) * Decimal(
                        "100"
                    )

                else:
                    unrealized_percent = Decimal(
                        "0"
                    )

                positions_value += (
                    market_value
                )

                unrealized_pnl += (
                    position_unrealized
                )

                positions.append(
                    PaperPosition(
                        pair=pair,

                        quantity=float(
                            quantity
                        ),

                        average_entry_price=float(
                            average_entry_price
                        ),

                        current_price=float(
                            current_price
                        ),

                        market_value=float(
                            market_value
                        ),

                        unrealized_pnl=float(
                            position_unrealized
                        ),

                        unrealized_pnl_percent=float(
                            unrealized_percent
                        ),
                    )
                )

            cash = self._decimal(
                account.cash
            )

            starting_cash = self._decimal(
                account.starting_cash
            )

            realized_pnl = self._decimal(
                account.realized_pnl
            )

            total_fees = self._decimal(
                account.total_fees
            )

            equity = (
                cash
                + positions_value
            )

            total_pnl = (
                equity
                - starting_cash
            )

            if starting_cash > 0:
                total_pnl_percent = (
                    total_pnl
                    / starting_cash
                ) * Decimal(
                    "100"
                )

            else:
                total_pnl_percent = Decimal(
                    "0"
                )

            return PaperAccount(
                starting_cash=float(
                    starting_cash
                ),

                cash=float(
                    cash
                ),

                positions_value=float(
                    positions_value
                ),

                equity=float(
                    equity
                ),

                realized_pnl=float(
                    realized_pnl
                ),

                unrealized_pnl=float(
                    unrealized_pnl
                ),

                total_pnl=float(
                    total_pnl
                ),

                total_pnl_percent=float(
                    total_pnl_percent
                ),

                total_fees=float(
                    total_fees
                ),

                positions=positions,
            )

    # =====================================================
    # TRADES
    # =====================================================

    async def get_trades(
        self,
    ) -> list[PaperTrade]:
        async with AsyncSessionLocal() as session:
            result = await session.execute(
                select(
                    PaperTradeEntity
                ).order_by(
                    PaperTradeEntity
                    .id
                    .desc()
                )
            )

            trades = (
                result
                .scalars()
                .all()
            )

            return [
                self
                ._trade_entity_to_model(
                    trade
                )
                for trade in trades
            ]

    # =====================================================
    # ENTITY -> PYDANTIC
    # =====================================================

    def _trade_entity_to_model(
        self,
        trade: PaperTradeEntity,
    ) -> PaperTrade:
        return PaperTrade(
            id=trade.id,

            timestamp=trade.timestamp,

            pair=trade.pair,

            side=trade.side,

            quantity=float(
                trade.quantity
            ),

            market_price=float(
                trade.market_price
            ),

            execution_price=float(
                trade.execution_price
            ),

            notional=float(
                trade.notional
            ),

            fee=float(
                trade.fee
            ),

            realized_pnl=float(
                trade.realized_pnl
            ),
        )


paper_trading_service = (
    PaperTradingService()
)