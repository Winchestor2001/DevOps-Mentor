"use strict";

const express = require("express");
const { createClient } = require("redis");

const REDIS_URL = process.env.REDIS_URL;
if (!REDIS_URL) {
  console.error("REDIS_URL oʻrnatilmagan (README ga qarang)");
  process.exit(1);
}
const PORT = Number(process.env.PORT || 3000);

// disableOfflineQueue: Redis yoʻq paytda buyruqlar navbatda osilib qolmasin, darrov xato bersin (→ 503)
const redis = createClient({ url: REDIS_URL, disableOfflineQueue: true });
redis.on("error", (err) => console.error("[redis]", err.message));

const app = express();

app.get("/health", async (_req, res) => {
  try {
    await redis.ping();
    res.json({ status: "ok" });
  } catch {
    res.status(503).json({ status: "redis unavailable" });
  }
});

app.get("/visits", async (_req, res) => {
  try {
    const visits = await redis.incr("visits");
    res.json({ visits });
  } catch {
    res.status(503).json({ error: "redis unavailable" });
  }
});

async function main() {
  // Redis hali tayyor boʻlmasa, client oʻzi qayta ulanadi; server esa darrov eshitadi.
  redis.connect().catch((err) => console.error("[redis] connect:", err.message));
  const server = app.listen(PORT, "0.0.0.0", () => console.log(`listening on ${PORT}`));
  const stop = () => server.close(() => redis.quit().finally(() => process.exit(0)));
  process.on("SIGTERM", stop);
  process.on("SIGINT", stop);
}

main();
