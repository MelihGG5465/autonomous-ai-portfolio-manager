from pathlib import Path

from sqlalchemy.ext.asyncio import (
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)

from sqlalchemy.orm import DeclarativeBase


# =========================================================
# PATHS
# =========================================================

BACKEND_DIR = (
    Path(__file__)
    .resolve()
    .parents[2]
)

DATA_DIR = (
    BACKEND_DIR
    / "data"
)

DATA_DIR.mkdir(
    parents=True,
    exist_ok=True,
)

DATABASE_PATH = (
    DATA_DIR
    / "paper_trading.db"
)

DATABASE_URL = (
    "sqlite+aiosqlite:///"
    f"{DATABASE_PATH.as_posix()}"
)


# =========================================================
# SQLALCHEMY BASE
# =========================================================

class Base(
    DeclarativeBase
):
    pass


# =========================================================
# ENGINE
# =========================================================

engine = create_async_engine(
    DATABASE_URL,

    echo=False,
)


# =========================================================
# SESSION FACTORY
# =========================================================

AsyncSessionLocal = (
    async_sessionmaker[
        AsyncSession
    ](
        bind=engine,

        expire_on_commit=False,
    )
)


# =========================================================
# INIT DATABASE
# =========================================================

async def init_database() -> None:
    # Import burada yapılıyor ki
    # modeller metadata'ya register olsun.
    from app.db import models  # noqa: F401

    async with engine.begin() as connection:
        await connection.run_sync(
            Base.metadata.create_all
        )


# =========================================================
# CLOSE DATABASE
# =========================================================

async def close_database() -> None:
    await engine.dispose()