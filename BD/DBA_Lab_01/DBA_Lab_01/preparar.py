"""Genera el secreto del laboratorio solo una vez. Python 3.9+."""
import os
import secrets
from pathlib import Path

path = Path(__file__).resolve().parent / ".clave-local"
try:
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
except FileExistsError:
    print("Se conserva la clave local existente.")
else:
    with os.fdopen(fd, "w", encoding="ascii") as handle:
        handle.write(secrets.token_hex(24))
    print("Clave creada en .clave-local. No la compartas.")
