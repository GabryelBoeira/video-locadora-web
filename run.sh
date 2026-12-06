#!/bin/bash
# Launcher na raiz do projeto.
# Sobe o stack completo (infra + video-locadora + bff + notification-service)
# delegando para docker/build-and-docker.sh.
#
# Uso:
#   ./run.sh full        # infra + todas as aplicações (build)
#   ./run.sh             # rebuild só das aplicações
#   ./run.sh bff         # rebuild de um serviço específico
set -e

cd "$(dirname "$0")/docker"
exec ./build-and-docker.sh "$@"
