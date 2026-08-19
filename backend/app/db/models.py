from decimal import Decimal

from sqlalchemy import (
    BigInteger,
    Integer,
    Numeric,
    String,
)

from sqlalchemy.orm import (
    Mapped,
    mapped_column,
)

from app.db.database import Base


# =========================================================
# PAPER ACCOUNT
# =========================================================

class PaperAccountEntity(
    Base
):
    __tablename__ = "paper_account"

    id: Mapped[int] = mapped_column(
        Integer,
        primary_key=True,
    )

    starting_cash: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
    )

    cash: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
    )

    realized_pnl: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
        default=Decimal("0"),
    )

    total_fees: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
        default=Decimal("0"),
    )


# =========================================================
# PAPER POSITION
# =========================================================

class PaperPositionEntity(
    Base
):
    __tablename__ = "paper_positions"

    pair: Mapped[str] = mapped_column(
        String(
            30,
        ),
        primary_key=True,
    )

    quantity: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
    )

    average_entry_price: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
    )


# =========================================================
# PAPER TRADE
# =========================================================

class PaperTradeEntity(
    Base
):
    __tablename__ = "paper_trades"

    id: Mapped[int] = mapped_column(
        Integer,
        primary_key=True,
        autoincrement=True,
    )

    timestamp: Mapped[int] = mapped_column(
        BigInteger,
        nullable=False,
        index=True,
    )

    pair: Mapped[str] = mapped_column(
        String(
            30,
        ),
        nullable=False,
        index=True,
    )

    side: Mapped[str] = mapped_column(
        String(
            4,
        ),
        nullable=False,
    )

    quantity: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
    )

    market_price: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
    )

    execution_price: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
    )

    notional: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
    )

    fee: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
    )

    realized_pnl: Mapped[Decimal] = mapped_column(
        Numeric(
            38,
            18,
        ),
        nullable=False,
        default=Decimal("0"),
    )