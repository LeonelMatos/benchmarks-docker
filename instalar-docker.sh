#!/usr/bin/env bash
# Instala o Docker Engine no Ubuntu
# Correr na Heavensdoor e na VM da nuvem. Guia oficial:
#   https://docs.docker.com/engine/install/ubuntu
set -euo pipefail

. /etc/os-release
if [ "${ID:-}" != "ubuntu" ]; then
  echo "Script foi feito para Ubuntu" >&2
  exit 1
fi

#1 Remover pacotes em conflito (pode dizer que não há nenhum)
sudo apt remove -y $(dpkg --get-selections docker.io docker-compose docker-compose-v2 \
    docker-doc docker-buildx podman-docker containerd runc 2>/dev/null | cut -f1) || true

#2 Repositório apt do Docker
sudo apt update
sudo apt install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
sudo apt update

#3 Instalar
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

#4 Verificar
sudo docker run --rm hello-world
echo
echo "--- Dados para a secção de setup do relatório ---"
sudo docker info | grep -E 'Server Version|Storage Driver|Cgroup|Kernel Version|Operating System' || true
