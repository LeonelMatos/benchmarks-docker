# Imagem de testes benchmark.sh (v5)
# Build:
#  docker build --pull --no-cache -t leonelmatos/vcd-bench:2 .
# caso tenha sido instalado uma vez anterior com a versão v4 de benchmarks.sh, então
# este dockerfile instalou as versões mais recentes com apt-get, em vez de versões iguais
# de testes anteriores.
# Run:
#  docker run --rm -it -v "$PWD/resultados/<nome>:/opt/resultados" leonelmatos/vcd-bench:2 [IP_IPERF3]
# Resultados em /opt/resultados
# ficheiros de teste do disco em $DISCO_DIR (por omissão /opt, overlay2)

FROM ubuntu:26.04
ENV DEBIAN_FRONTEND=noninteractive

# Configuração do ambiente
# procps: free, kill, uptime
# programas ficam fixos na imagem, mesmas versões
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl build-essential sysbench iozone3 fio iperf3 procps \
    && rm -rf /var/lib/apt/lists/*

# STREAM e RAMspeed compilados na imagem
COPY src/stream.c /opt/STREAM/stream.c
COPY src/ramsmp-3.5.0.tar.gz /opt/ramsmp-3.5.0.tar.gz
RUN echo "39fb15493fb3c293575746d56f6ab9faaa1d876d8b1f0d8e5a4042d2ace95839  /opt/ramsmp-3.5.0.tar.gz" | sha256sum -c - \
 && gcc -O3 -fopenmp /opt/STREAM/stream.c -o /opt/STREAM/stream \
 && mkdir -p /opt/ramspeed-smp \
 && tar -xzf /opt/ramsmp-3.5.0.tar.gz -C /opt/ramspeed-smp --strip-components=1 \
 && sed -i 's/-Wl,-O /-Wl,-O1 /g' /opt/ramspeed-smp/build.sh \
 && cd /opt/ramspeed-smp && mkdir -p temp && (yes | sh build.sh Linux) \
 && test -x /opt/ramspeed-smp/ramsmp

COPY benchmark.sh /opt/benchmark.sh


# Os args do docker run passam para o script (ex. IP do servidor)
ENTRYPOINT ["bash", "/opt/benchmark.sh"]
