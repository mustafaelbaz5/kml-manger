"""Entry point for both `python run.py` (dev) and the PyInstaller-bundled exe.

Flutter launches this (or the compiled exe) as a subprocess and passes the
port via the PORT environment variable, e.g.:
    PORT=8765 python run.py
Defaults to 8765 if unset, for standalone/manual runs.
"""

from __future__ import annotations

import os

import uvicorn

if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8765"))
    uvicorn.run("app.main:app", host="127.0.0.1", port=port, log_level="info")
