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
sudo docker build -t vcd-bench:1 .

#Registar o ambiente para a secção de setup do relatório
sudo docker info > docker-info.txt
df -hT "$(sudo docker info --format '{{.DockerRootDir}}')"   
#tem de ser a partição do teste nativo

#Teste curto
sudo docker run --rm -it -e REPETICOES=1 -e TEMPO=5 \
  -v "$PWD/resultados/teste:/opt/resultados" vcd-bench:1

#Corrida completa (~1 h). O IP do servidor iperf3 é opcional
sudo docker run --rm -it \
  -v "$PWD/resultados/contentor-local:/opt/resultados" vcd-bench:1 IP_DO_SERVIDOR
```

Os resultados (`.txt`, `.csv`, `.log`) ficam em `resultados/<nome>/`, com dono root:
`sudo chown -R "$USER": resultados` para os editar.

## Como isto funciona

- Só a pasta `resultados/` é partilhada com a máquina (bind mount). Os ficheiros de teste do
  disco ficam em `/opt`, na camada de escrita do contentor (overlay2): é a configuração por
  omissão do Docker, a que se está a medir.
- Os pacotes ficam fixos na imagem, por isso todas as corridas usam as mesmas versões.

## Notas

- Se o `docker build` falhar no `iozone3` (está no repositório multiverse), acrescentar
  `multiverse` às `Components` de `/etc/apt/sources.list.d/ubuntu.sources` antes do `apt-get update`.
