#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/laboratorio"

if [[ -n "$(docker compose ps -a -q)" ]]; then
    echo "Já existe um container deste laboratório."
    echo "Use um ambiente novo para executar todos os testes."
    exit 1
fi

teste() {
    echo
    echo "========================================"
    echo "$1"
    echo "========================================"
    shift
    "$@"
    echo "[OK] Teste concluído"
}

teste "01 - Sintaxe Bash" bash -n demo.sh
teste "02 - Configuração Docker" docker compose config -q
teste "03 - Inicialização" bash demo.sh init
teste "04 - Concorrência" bash demo.sh parallel
teste "05 - Integridade" bash demo.sh verify
teste "06 - Reexecução" bash demo.sh migrate
teste "07 - Rollback" bash demo.sh fail
teste "08 - Checksum" bash demo.sh tamper
teste "09 - Versão ausente" bash demo.sh missing
teste "10 - Validação final" bash demo.sh verify
teste "11 - Containers" docker compose ps

echo
echo "TODOS OS 11 TESTES FORAM APROVADOS"
