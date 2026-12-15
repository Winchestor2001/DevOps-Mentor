import asyncio
import os
from contextlib import asynccontextmanager
from datetime import datetime

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy import DateTime, String, func, select, text
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

DATABASE_URL = os.environ.get("DATABASE_URL")
if not DATABASE_URL:
    raise RuntimeError("DATABASE_URL oʻrnatilmagan (README ga qarang)")

engine = create_async_engine(DATABASE_URL, pool_pre_ping=True)
Session = async_sessionmaker(engine, expire_on_commit=False)


class Base(DeclarativeBase):
    pass


class Note(Base):
    __tablename__ = "notes"

    id: Mapped[int] = mapped_column(primary_key=True)
    text: Mapped[str] = mapped_column(String(200))
    created_at: Mapped[datetime] =mapped_column(DateTime(timezone=True), server_default=func.now())


class NoteIn(BaseModel):
    text: str = Field(min_length=1, max_length=200)


async def init_db(retries: int = 30, delay: float = 1.0) -> None:
    """Baza hali tayyor boʻlmasligi mumkin — qayta urinib koʻramiz."""
    for attempt in range(1, retries + 1):
        try:
            async with engine.begin() as conn:
                await conn.run_sync(Base.metadata.create_all)
            return
        except Exception as exc:  # noqa: BLE001
            print(f"[db] urinish {attempt}/{retries}: {exc.__class__.__name__}", flush=True)
            await asyncio.sleep(delay)
    raise RuntimeError("Bazaga ulanib boʻlmadi")


@asynccontextmanager
async def lifespan(_: FastAPI):
    await init_db()
    yield
    await engine.dispose()


app = FastAPI(title="Notes API", lifespan=lifespan)


@app.get("/health")
async def health() -> dict[str, str]:
    try:
        async with Session() as s:
            await s.execute(text("SELECT 1"))
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=503, detail="db unavailable") from exc
    return {"status": "ok"}


@app.post("/notes", status_code=201)
async def create_note(body: NoteIn) -> dict[str, int | str]:
    async with Session() as s:
        note = Note(text=body.text)
        s.add(note)
        await s.commit()
        return {"id": note.id, "text": note.text}


@app.get("/notes")
async def list_notes() -> list[dict[str, int | str]]:
    async with Session() as s:
        rows = (await s.execute(select(Note).order_by(Note.id))).scalars().all()
        return [{"id": n.id, "text": n.text} for n in rows]
