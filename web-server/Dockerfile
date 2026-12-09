# Servidor REST
# FastAPI/uvicorn instalado por apt na VM
# Build:  docker build --pull --no-cache -t leonelmatos/vcd-rest:1 .
#  (Build de project root) docker build ... web-server/
# Run:    docker run --rm -p 8080:8080 leonelmatos/vcd-rest:1
FROM ubuntu:26.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      python3 python3-fastapi python3-uvicorn \
    && rm -rf /var/lib/apt/lists/*
COPY server.py /opt/app/server.py
WORKDIR /opt/app
# WORKERS = número de processos (4 vCPUs na cloud VM)
# PORT. Cloud Run indica a porta nessa variável
ENV WORKERS=4 PORT=8080
EXPOSE 8080
CMD ["sh", "-c", "exec python3 -m uvicorn server:app --host 0.0.0.0 --port ${PORT} --workers ${WORKERS} --no-access-log"]