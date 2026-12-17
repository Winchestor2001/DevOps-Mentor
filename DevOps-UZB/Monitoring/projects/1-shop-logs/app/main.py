"""shop-api — Monitoring moduli demo ilovasi (1-dars versiyasi).

Har FAIL_EVERY-chi /checkout so'rovi 500 qaytaradi (deterministik xato — hisob-kitob uchun).
"""
import os

from fastapi import FastAPI, HTTPException

app = FastAPI(title="shop-api")

FAIL_EVERY = int(os.getenv("FAIL_EVERY", "10"))
PRODUCTS = [
    {"id": 1, "name": "Choy", "price": 18000},
    {"id": 2, "name": "Non", "price": 4000},
    {"id": 3, "name": "Sut", "price": 12000},
]
_checkouts = 0


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}


@app.get("/products")
def products() -> list[dict]:
    return PRODUCTS


@app.post("/checkout", status_code=201)
def checkout() -> dict:
    global _checkouts
    _checkouts += 1
    if FAIL_EVERY and _checkouts % FAIL_EVERY == 0:
        raise HTTPException(status_code=500, detail="payment gateway timeout")
    return {"order_id": _checkouts}
