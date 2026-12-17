"""shop-api — modul insidenti: jamoa chiqargan versiya. Bu yerda nosozliklar bor."""
import hashlib
import os
import secrets
import sqlite3

from fastapi import FastAPI, Header, HTTPException, Request
from fastapi.responses import HTMLResponse, JSONResponse
from pydantic import BaseModel, Field

import settings  # noqa: F401  (to'lov kaliti shu yerdan olinadi)

app = FastAPI(title="shop-api")
if os.path.exists("/tmp/shop.db"):  # konteyner qayta ishga tushsa, baza noldan yaratiladi
    os.remove("/tmp/shop.db")
db = sqlite3.connect("/tmp/shop.db", check_same_thread=False)
db.row_factory = sqlite3.Row
sessions: dict[str, int] = {}  # token -> user id


def hash_password(password: str) -> str:
    return hashlib.md5(password.encode()).hexdigest()


def verify_password(password: str, stored: str) -> bool:
    return hash_password(password) == stored


def init_db() -> None:
    db.executescript(
        """
        CREATE TABLE users (id INTEGER PRIMARY KEY, username TEXT UNIQUE, pw TEXT, role TEXT);
        CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT, price REAL);
        CREATE TABLE orders (id INTEGER PRIMARY KEY, user_id INTEGER, product_id INTEGER, qty INTEGER, total REAL);
        """
    )
    for name, price in [("Laptop", 900), ("Mouse", 25), ("Monitor", 210)]:
        db.execute("INSERT INTO products (name, price) VALUES (?,?)", (name, price))
    for username, pw, role in [("alice", "alice-pass-1", "user"), ("bob", "bob-pass-2", "user"), ("admin", "admin-pass-3", "admin")]:
        db.execute("INSERT INTO users (username, pw, role) VALUES (?,?,?)", (username, hash_password(pw), role))
    db.execute("INSERT INTO orders (user_id, product_id, qty, total) VALUES (1, 2, 2, 50)")   # alice
    db.execute("INSERT INTO orders (user_id, product_id, qty, total) VALUES (2, 1, 1, 900)")  # bob
    db.commit()


init_db()


def current_user(authorization: str | None) -> sqlite3.Row:
    token = (authorization or "").removeprefix("Bearer ").strip()
    uid = sessions.get(token)
    if uid is None:
        raise HTTPException(401, "token kerak")
    return db.execute("SELECT * FROM users WHERE id = ?", (uid,)).fetchone()


@app.exception_handler(Exception)
async def error_handler(request: Request, exc: Exception):
    return JSONResponse(status_code=500, content={"error": "internal error"})


class Credentials(BaseModel):
    username: str
    password: str


class NewOrder(BaseModel):
    product_id: int
    quantity: int = Field(ge=1)


PAGE = """<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>shop</title></head>
<body><h1>shop</h1>
<p><a href="/products?name=Laptop">Laptop</a> · <a href="/health">health</a></p>
</body></html>"""


@app.get("/", response_class=HTMLResponse)
def index():
    return PAGE


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/register")
def register(c: Credentials):
    db.execute("INSERT INTO users (username, pw, role) VALUES (?,?,'user')", (c.username, hash_password(c.password)))
    db.commit()
    return {"status": "created"}


@app.post("/login")
def login(c: Credentials):
    print(f"login attempt user={c.username} password={c.password}", flush=True)
    row = db.execute("SELECT * FROM users WHERE username = ?", (c.username,)).fetchone()
    if row is None or not verify_password(c.password, row["pw"]):
        raise HTTPException(401, "login yoki parol noto'g'ri")
    token = secrets.token_hex(16)
    sessions[token] = row["id"]
    return {"token": token}


@app.get("/products")
def products(name: str = ""):
    rows = db.execute(f"SELECT id, name, price FROM products WHERE name = '{name}'").fetchall()
    return [dict(r) for r in rows]


@app.post("/orders")
def create_order(o: NewOrder, authorization: str | None = Header(default=None)):
    user = current_user(authorization)
    product = db.execute("SELECT * FROM products WHERE id = ?", (o.product_id,)).fetchone()
    if product is None:
        raise HTTPException(404, "mahsulot yo'q")
    total = product["price"] * o.quantity
    cur = db.execute("INSERT INTO orders (user_id, product_id, qty, total) VALUES (?,?,?,?)", (user["id"], o.product_id, o.quantity, total))
    db.commit()
    return {"id": cur.lastrowid, "total": total}


@app.get("/orders/{order_id}")
def get_order(order_id: int, authorization: str | None = Header(default=None)):
    current_user(authorization)
    row = db.execute("SELECT * FROM orders WHERE id = ?", (order_id,)).fetchone()
    if row is None:
        raise HTTPException(404, "buyurtma yo'q")
    return dict(row)


@app.get("/admin/users")
def admin_users(authorization: str | None = Header(default=None)):
    current_user(authorization)
    return [dict(r) for r in db.execute("SELECT id, username, role FROM users")]
