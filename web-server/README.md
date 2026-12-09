# Benchmark REST (web-server)

Mede pedidos por segundo e latência de um servidor REST (FastAPI) com wrk

## Preparação

Instalar o wrk e dar permissão de execução ao script de carga

```bash
cd ~/uni/virtualizacao/benchmarks-docker
sudo apt install -y wrk
chmod +x web-server/load.sh
```

Instalar a imagem do Docker Hub

```bash
docker pull leonelmatos/vcd-rest:1
```

## Teste local (teste controlo)

Arrancar o servidor nos CPUs 0-3, correr a carga nos CPUs 4-7 e parar o container

```bash
docker run --rm -d --name rest --cpuset-cpus 0-3 -p 8080:8080 leonelmatos/vcd-rest:1
taskset -c 4-7 ./web-server/load.sh http://localhost:8080 bridges-container
docker stop rest
```

## Resultados

Mover os CSV para a pasta de resultados

```bash
mkdir -p resultados/rest/bridges
mv resultados-rest/bridges-*.csv resultados/rest/bridges/
git add -f resultados/rest/bridges/
```
