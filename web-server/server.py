""" Rest Server para benchmark de Docker containers em cloud
Trabalho realizado para a cadeira de Virtualização e Centro de Dados
    Joana Moreira, Leonel Matos, Fernando Gomes
04/12/2026

Endpoints para testes de conexão, latência e processamento fazem uma quantidade fixa de processamento

    GET /ping : mede latência de rede
    GET /cpu  : mede CPU com cálculo SHA-256
    GET /mem  : mede RAM, cria e mede listas
    GET /disk : mede disco, read/write, sincroniza e lê um ficheiro

Correr
uvicorn server:app --host 0.0.0.0 --port 8080 --workers 4

"""

import hashlib
import os
import random
import tempfile

from fastapi import FastAPI

CPU_ITERACOES = int(os.environ.get("CPU_ITERACOES", "20000"))
MEM_ELEMENTOS = int(os.environ.get("MEM_ELEMENTOS", "200000"))
DISK_KB = int(os.environ.get("DISK_KB", "64"))
DISK_DIR = os.environ.get("DISK_DIR", tempfile.gettempdir())

BLOCK = os.urandom(DISK_KB * 1024)

app = FastAPI()

@app.get("/ping")
def ping():
    return {"ok": True}

@app.get("/cpu")
def cpu():
    h = b"vcd"
    for _ in range(CPU_ITERACOES):
        h = hashlib.sha256(h).digest()
    return {"hash": h.hex()[:16]}


@app.get("/mem")
def mem():
    dados = [random.random() for _ in range(MEM_ELEMENTOS)]
    dados.sort()
    return {"median": dados[MEM_ELEMENTOS // 2]}

@app.get("/disk")
def disk():
    fd, path = tempfile.mkstemp(dir=DISK_DIR)
    try:
        with os.fdopen(fd, "wb") as f:
            f.write(BLOCK)
            f.flush()
            os.fsync(f.fileno())
        with open(path, "rb") as f:
            n = len(f.read())
    finally:
        os.remove(path)
    return {"bytes": n}