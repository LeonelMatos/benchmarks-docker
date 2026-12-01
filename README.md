# benchmarks-docker

Teste em bash para medir CPU, memória, disco e rede num docker container.

| Ficheiro | O que faz |
|---|---|
| `benchmark.sh` | Script de benchmark |
| `Dockerfile` | `ubuntu:26.04` + os mesmos pacotes; corre o script ao arrancar o contentor e fecha-o no fim |
| `instalar-docker.sh` | Instala o Docker |

## Passos

```bash
#Instalar o Docker
bash instalar-docker.sh

#Construir a imagem
docker build -t leonelmatos/vcd-bench:2 .

#Registar o ambiente para a secção de setup do relatório
docker info > docker-info.txt
df -hT "$(docker info --format '{{.DockerRootDir}}')"   
#tem de ser a partição do teste nativo

#Teste curto
docker run --rm -it -e REPETICOES=1 -e TEMPO=5 \
  -v "$PWD/resultados/teste:/opt/resultados" vcd-bench:2

#Corrida completa (~1 h). O IP do servidor iperf3 é opcional
docker run --rm -it \
  -v "$PWD/resultados/contentor-local:/opt/resultados" vcd-bench:2 IP_DO_SERVIDOR
```

Caso os resultados (`.txt`, `.csv`, `.log`)  em `resultados/<nome>/`ficarem com dono root:
`sudo chown -R "$USER": resultados` para os editar.

## Servidor iperf3 num segundo container

O teste de rede precisa de um servidor `iperf3 -s`. A imagem já traz o iperf3, por isso o
servidor pode ser um segundo container da mesma imagem.

**Noutra máquina da rede**

```bash
#servidor
docker run -d --rm --name iperf3-server -p 5201:5201 \
  --entrypoint iperf3 leonelmatos/vcd-bench:2 -s

#máquina de testes
docker run --rm -it -v "$PWD/resultados/contentor-local:/opt/resultados" \
  leonelmatos/vcd-bench:2 192.168.1.50
```

A corrida nativa usa o mesmo servidor: `bash benchmark.sh 192.168.1.50`

**Na mesma máquina** (rede bridge entre containers)

```bash
docker network create bench-net
docker run -d --rm --name iperf3-server --network bench-net \
  --entrypoint iperf3 leonelmatos/vcd-bench:2 -s
docker run --rm -it --network bench-net \
  -v "$PWD/resultados/contentor-bridge:/opt/resultados" leonelmatos/vcd-bench:2 iperf3-server
```

Aqui o tráfego não sai da máquina: mede a rede virtual do Docker (bridge e veth), não a placa
de rede, por isso não se compara com a corrida nativa contra outra máquina. O nome
`iperf3-server` só é resolvido numa rede criada com `docker network create`, não na rede
`bridge` por omissão.

Para ver os testes a chegar: `docker logs -f iperf3-server`. Para parar: `docker stop
iperf3-server` (o `--rm` apaga o container).

## Como isto funciona

- Só a pasta `resultados/` é partilhada com a máquina (bind mount). Os ficheiros de teste do
  disco ficam em `/opt`, na camada de escrita do contentor (overlay2): é a configuração por
  omissão do Docker, a que se está a medir.
- Os pacotes ficam fixos na imagem, por isso todas as corridas usam as mesmas versões.

## Notas

- Se o `docker build` falhar no `iozone3` (está no repositório multiverse), acrescentar
  `multiverse` às `Components` de `/etc/apt/sources.list.d/ubuntu.sources` antes do `apt-get update`.
