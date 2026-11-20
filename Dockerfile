# Container de testes
# Build:
# sudo docker build -t bench:1 .
# Run:
# sudo docker run --rm -it -e REPETICOES=1 -e TEMPO=5 -v "$PWD/resultados/teste:/opt/resultados" bench:1 
# Resultados em /opt/resultados
# Os ficheiros de teste do disco ficam em /opt

FROM ubuntu:26.04
ENV DEBIAN_FRONTEND=noninteractive

# Configuração do ambiente
# TODO verificar ca-certificates para downloads https para STREAM
# procps: free, kill, uptime, o container não os traz
# programas ficam fixos na imagem, mesmas versões
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl build-essential sysbench iozone3 fio iperf3 procps \
    && rm -rf /var/lib/apt/lists/*

COPY benchmark.sh /opt/benchmark.sh

# Os args do docker run passam para o script (ex. IP do servidor)
ENTRYPOINT ["bash", "/opt/benchmark.sh"]
