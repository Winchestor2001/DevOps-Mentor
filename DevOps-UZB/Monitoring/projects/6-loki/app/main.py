"""shop-api — Monitoring moduli demo ilovasi (6-dars versiyasi: strukturali JSON log).

Har soʻrov uchun bitta JSON satr: stdout ga va LOG_FILE ga. Har FAIL_EVERY-chi /checkout xato beradi.
"""
import json
import logging
import os
import sys
import time

from fastapi import FastAPI, HTTPException, Request, Response
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

app = FastAPI(title="shop-api")

FAIL_EVERY = int(os.getenv("FAIL_EVERY", "10"))
LATENCY_MS = int(os.getenv("LATENCY_MS", "0"))
LOG_FILE = os.getenv("LOG_FILE", "/var/log/shop/app.log")
PRODUCTS = [
    {"id": 1, "name": "Choy", "price": 18000},
    {"id": 2, "name": "Non", "price": 4000},
    {"id": 3, "name": "Sut", "price": 12000},
]
_checkouts = 0

REQUESTS = Counter("http_requests_total", "Jami HTTP soʻrovlar", ["method", "route", "status"])
DURATION = Histogram(
    "http_request_duration_seconds", "HTTP soʻrov davomiyligi", ["route"],
    buckets=(0.05, 0.1, 0.25, 0.5, 1, 2.5),
)

logger = logging.getLogger("shop")
logger.setLevel(logging.INFO)
logger.propagate = False
logger.addHandler(logging.StreamHandler(sys.stdout))
try:
    os.makedirs(os.path.dirname(LOG_FILE), exist_ok=True)
    logger.addHandler(logging.FileHandler(LOG_FILE, encoding="utf-8"))
except OSError:
    pass  # fayl yozilmasa ham ilova ishlayveradi (faqat stdout)


def log(level: str, msg: str, **fields) -> None:
    logger.info(json.dumps({"ts": time.strftime("%Y-%m-%dT%H:%M:%S%z"), "level": level, "msg": msg, **fields}))


@app.middleware("http")
async def measure(request: Request, call_next):
    started = time.perf_counter()
    response = await call_next(request)
    elapsed = time.perf_counter() - started
    route = request.scope.get("route")
    path = route.path if route else "unknown"
    if path != "/metrics":
        REQUESTS.labels(request.method, path, str(response.status_code)).inc()
        DURATION.labels(path).observe(elapsed)
        log("error" if response.status_code >= 500 else "info", "request",
            method=request.method, route=path, status=response.status_code, duration_ms=round(elapsed * 1000))
    return response


@app.get("/metrics", include_in_schema=False)
def metrics() -> Response:
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}


@app.get("/products")
def products() -> list[dict]:
    if LATENCY_MS:
        time.sleep(LATENCY_MS / 1000)
    return PRODUCTS


@app.post("/checkout", status_code=201)
def checkout() -> dict:
    global _checkouts
    _checkouts += 1
    if FAIL_EVERY and _checkouts % FAIL_EVERY == 0:
        log("error", "payment failed", order_id=_checkouts, reason="gateway_timeout")
        raise HTTPException(status_code=500, detail="payment gateway timeout")
    log("info", "order created", order_id=_checkouts)
    return {"order_id": _checkouts}
