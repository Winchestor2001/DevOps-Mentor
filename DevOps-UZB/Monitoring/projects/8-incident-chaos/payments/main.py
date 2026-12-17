"""payments — toʻlov servisi (demo). Har FAIL_EVERY-chi /charge xato beradi, har soʻrov PAY_LATENCY_MS kutadi."""
import os
import time

from fastapi import FastAPI, HTTPException
from opentelemetry import trace
from opentelemetry.exporter.otlp.proto.http.trace_exporter import OTLPSpanExporter
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor

app = FastAPI(title="payments")
FAIL_EVERY = int(os.getenv("FAIL_EVERY", "10"))
PAY_LATENCY_MS = int(os.getenv("PAY_LATENCY_MS", "200"))
_charges = 0

if os.getenv("OTEL_SDK_DISABLED", "false").lower() != "true":
    provider = TracerProvider(resource=Resource.create({"service.name": "payments"}))
    provider.add_span_processor(BatchSpanProcessor(OTLPSpanExporter(
        endpoint=os.getenv("OTEL_EXPORTER_OTLP_ENDPOINT", "http://tempo:4318") + "/v1/traces")))
    trace.set_tracer_provider(provider)
    FastAPIInstrumentor.instrument_app(app)


@app.post("/charge")
def charge(body: dict) -> dict:
    global _charges
    _charges += 1
    time.sleep(PAY_LATENCY_MS / 1000)
    if FAIL_EVERY and _charges % FAIL_EVERY == 0:
        raise HTTPException(status_code=500, detail="gateway timeout")
    return {"status": "paid"}
