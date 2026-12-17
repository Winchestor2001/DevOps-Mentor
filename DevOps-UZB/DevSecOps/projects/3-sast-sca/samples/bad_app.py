import subprocess

import requests
import yaml
from flask import Flask, request

app = Flask(__name__)


@app.get("/ping")
def ping():
    host = request.args.get("host", "127.0.0.1")
    out = subprocess.run(f"ping -c1 {host}", shell=True, capture_output=True, text=True)
    return out.stdout


@app.post("/config")
def load_config():
    return str(yaml.load(request.data, Loader=yaml.Loader))


@app.get("/fetch")
def fetch():
    r = requests.get(request.args["url"], verify=False, timeout=5)
    return r.text


@app.get("/calc")
def calc():
    return str(eval(request.args.get("expr", "1")))


if __name__ == "__main__":
    app.run(host="0.0.0.0", debug=True)
