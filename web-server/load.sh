#!/bin/bash
# Gerador de carga para o benchmark com servidor REST
# Corre numa VM separada

#REQUISITOS
#   chmod +x web-server/load.sh
#   sudo apt install wrk

# USO
#   ./load.sh http://<IP>:8080 config-name
#   REPETICOES=3 DURACAO=30 ./load.sh ...

# Para cada endpoint corre wrk REPETICOES vezes e grava pedidos/s, latência e erros num CSV.

#REQUISITOS
# wrk (sudo apt install wrk)

export LC_ALL=C #ponto decimal CSV, evita locale do sistema

URL="${1:?Uso: $0 URL NOME}"
NOME="${2:?Uso: $0 URL NOME}"
REPETICOES="${REPETICOES:-3}"
DURACAO="${DURACAO:-30}"
THREADS="${THREADS:-4}" # threads do wrk (client-side)
ENDPOINTS="${ENDPOINTS:-ping cpu mem disk}"
CONCORRENCIA="${CONCORRENCIA:-1 4 16 64 256}"


#Verificações
command -v wrk > /dev/null || { echo "Falta o wrk: sudo apt install wrk"; exit 1; }
# TEMPORARIO 1 call ao server
#curl -fsS "$URL/ping" >/dev/null || { echo "O servidor não responde em $URL/ping"; exit 1; }

#server call até 30s que responda
for _ in $(seq 1 30); do
    curl -fsS "$URL/ping" >/dev/null 2>&1 && break
    sleep 1
done
curl -fsS "$URL/ping" >/dev/null || { echo "O servidor não responde em $URL/ping"; exit 1; }

#Prep CSV
mkdir -p resultados-rest
CSV="resultados-rest/${NOME}_$(date +%Y-%m-%d_%H-%M-%S).csv"
echo "configuracao,endpoint,ligacoes,repeticao,pedidos_s,lat_p50_ms,lat_p90_ms,lat_p99_ms,erros" > "$CSV"

#converte 1.23ms, 850.00us ou 1.10s em milissegundos
ms() { awk -v v="$1" 'BEGIN {
    n = v + 0
    if (v ~ /us$/) n /= 1000; else if (v ~ /ms$/) n = n; else if (v ~ /s$/) n *= 1000
    printf "%.3f", n }'; }

for EP in $ENDPOINTS; do
    for C in $CONCORRENCIA; do
        T=$(( C < THREADS ? C : THREADS ))
        for i in $(seq 1 "$REPETICOES"); do
            SAIDA="$(wrk -t"$T" -c"$C" -d"${DURACAO}s" --latency "$URL/$EP")"
            RPS=$(echo "$SAIDA" | awk '/Requests\/sec/ {print $2}')
            P50=$(ms "$(echo "$SAIDA" | awk '$1 == "50%" {print $2}')")
            P90=$(ms "$(echo "$SAIDA" | awk '$1 == "90%" {print $2}')")
            P99=$(ms "$(echo "$SAIDA" | awk '$1 == "99%" {print $2}')")
            # erros: respostas não-2xx + erros de socket
            ERR=$(echo "$SAIDA" | awk '/Non-2xx/ {e += $NF} /Socket errors/ {
                    for (k = 1; k <= NF; k++) if ($k ~ /^[0-9]+,?$/) e += $k } END {print e + 0}')
            echo "$NOME,$EP,$C,$i,$RPS,$P50,$P90,$P99,$ERR" | tee -a "$CSV"
        done
    done
done

echo "CSV: $CSV"