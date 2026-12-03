#!/usr/bin/env bash
set -euo pipefail

echo "=== CityVision AI — Setup Automatizado (Linux/macOS) ==="

# 0. Garantir que estamos na raiz do repositório
if [ ! -d "workflows" ] && [ -d "N8N-Accenture-PortoDigital/workflows" ]; then
  echo "[INFO] Entrando na pasta N8N-Accenture-PortoDigital..."
  cd N8N-Accenture-PortoDigital
fi

if [ ! -d "workflows" ]; then
  echo "[AVISO] Pasta 'workflows' não encontrada no diretório atual ($(pwd))."
  echo "        Execute este script dentro da pasta do repositório N8N-Accenture-PortoDigital."
fi

# 1. Verificar ou instalar Docker automaticamente (Linux)
if ! command -v docker >/dev/null 2>&1; then
  if [ "$(uname -s)" = "Linux" ]; then
    echo "[INFO] Docker não encontrado. Instalando via script oficial (https://get.docker.com)..."
    if command -v curl >/dev/null 2>&1; then
      curl -fsSL https://get.docker.com | sh
    elif command -v wget >/dev/null 2>&1; then
      wget -qO- https://get.docker.com | sh
    else
      echo "Erro: nem 'curl' nem 'wget' encontrados para baixar o Docker. Instale o Docker manualmente: https://docs.docker.com/get-docker/"
      exit 1
    fi

    if command -v systemctl >/dev/null 2>&1; then
      sudo systemctl enable --now docker || true
    fi
    if [ -n "${USER:-}" ] && id -nG "$USER" | grep -qv '\bdocker\b'; then
      sudo usermod -aG docker "$USER" || true
      echo "[INFO] Usuário '$USER' adicionado ao grupo docker (pode exigir novo login na próxima vez)."
    fi
  else
    echo "Erro: Docker não encontrado. Instale o Docker Desktop (https://docs.docker.com/get-docker/) e tente novamente."
    exit 1
  fi
fi

# Definir prefixo sudo caso o usuário atual ainda não tenha permissão no socket do Docker
DOCKER_CMD="docker"
if ! docker info >/dev/null 2>&1; then
  if [ "$(uname -s)" = "Linux" ] && command -v systemctl >/dev/null 2>&1; then
    echo "[INFO] Iniciando serviço Docker..."
    sudo systemctl start docker || true
    sleep 2
  fi

  if docker info >/dev/null 2>&1; then
    DOCKER_CMD="docker"
  elif sudo docker info >/dev/null 2>&1; then
    echo "[INFO] Usando 'sudo docker' nesta sessão."
    DOCKER_CMD="sudo docker"
  else
    echo "Erro: O daemon do Docker não está rodando. Inicie o Docker e tente novamente."
    exit 1
  fi
fi

if ! $DOCKER_CMD compose version >/dev/null 2>&1; then
  echo "Erro: Plugin 'docker compose' não encontrado. Instale o Docker Compose v2."
  exit 1
fi
echo "[OK] Docker e Docker Compose prontos."

# 2. Preparar .env.cityvision
ENV_FILE=".env.cityvision"
if [ ! -f "$ENV_FILE" ]; then
  if [ -f "infrastructure/postgres/.env.cityvision.example" ]; then
    cp infrastructure/postgres/.env.cityvision.example "$ENV_FILE"
    echo "[OK] Criado $ENV_FILE a partir do exemplo."
  else
    cat << 'EOF' > "$ENV_FILE"
POSTGRES_DB=cityvision
POSTGRES_USER=cityvision_migrator
POSTGRES_PASSWORD=cityvision_migrator_dev
CITYVISION_APP_USER=cityvision_app
CITYVISION_APP_PASSWORD=cityvision_app_dev
EOF
    echo "[OK] Criado $ENV_FILE padrão."
  fi
fi

# Carregar variáveis do .env.cityvision
set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

CITYVISION_APP_USER="${CITYVISION_APP_USER:-cityvision_app}"
CITYVISION_APP_PASSWORD="${CITYVISION_APP_PASSWORD:-cityvision_app_dev}"

# 3. Criar docker-compose.yml se não existir
if [ ! -f "docker-compose.yml" ]; then
  cat << 'EOF' > docker-compose.yml
volumes:
  cityvision-pgdata:
  n8n-data:

services:
  postgres-cityvision:
    image: postgres:16-alpine
    container_name: n8n-postgres-cityvision-1
    restart: unless-stopped
    env_file:
      - .env.cityvision
    volumes:
      - cityvision-pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U $${POSTGRES_USER} -d $${POSTGRES_DB}"]
      interval: 5s
      timeout: 3s
      retries: 15

  n8n:
    image: n8nio/n8n:latest
    container_name: n8n-n8n-1
    restart: unless-stopped
    ports:
      - "127.0.0.1:5678:5678"
    environment:
      - N8N_HOST=127.0.0.1
      - N8N_PORT=5678
      - N8N_PROTOCOL=http
      - WEBHOOK_URL=http://127.0.0.1:5678/
      - GENERIC_TIMEZONE=America/Recife
    volumes:
      - n8n-data:/home/node/.n8n
      - ./workflows:/tmp/cityvision-workflows:ro
    depends_on:
      postgres-cityvision:
        condition: service_healthy
EOF
  echo "[OK] Gerado docker-compose.yml."
fi

# 4. Subir containers
echo "Subindo containers..."
$DOCKER_CMD compose up -d

# 5. Aguardar PostgreSQL ficar pronto
echo "Aguardando PostgreSQL..."
until $DOCKER_CMD exec n8n-postgres-cityvision-1 pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" >/dev/null 2>&1; do
  sleep 2
done
echo "[OK] PostgreSQL pronto."

# 6. Criar role de aplicação restrita (necessária antes da migração 003_knowledge_base.sql)
echo "Garantindo role de aplicação ($CITYVISION_APP_USER)..."
$DOCKER_CMD exec -i n8n-postgres-cityvision-1 psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" << EOF
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '${CITYVISION_APP_USER}') THEN
    EXECUTE format('CREATE ROLE %I LOGIN PASSWORD %L', '${CITYVISION_APP_USER}', '${CITYVISION_APP_PASSWORD}');
  END IF;
END
\$\$;
EOF
echo "[OK] Role $CITYVISION_APP_USER garantida."

# 7. Aplicar Migrations em ordem
if [ -d "database/migrations" ]; then
  for f in database/migrations/*.sql; do
    [ -e "$f" ] || continue
    echo "Aplicando migration: $f"
    $DOCKER_CMD exec -i n8n-postgres-cityvision-1 psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" < "$f"
  done
fi

# 8. Conceder permissões de aplicação no schema cityvision
echo "Aplicando permissões da role $CITYVISION_APP_USER no schema cityvision..."
$DOCKER_CMD exec -i n8n-postgres-cityvision-1 psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" << EOF
GRANT USAGE ON SCHEMA cityvision TO "${CITYVISION_APP_USER}";
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA cityvision TO "${CITYVISION_APP_USER}";
ALTER DEFAULT PRIVILEGES IN SCHEMA cityvision GRANT SELECT, INSERT, UPDATE ON TABLES TO "${CITYVISION_APP_USER}";
EOF
echo "[OK] Permissões aplicadas."

# 9. Aplicar Seeds em ordem
if [ -d "database/seeds" ]; then
  for f in database/seeds/*.sql; do
    [ -e "$f" ] || continue
    echo "Aplicando seed: $f"
    $DOCKER_CMD exec -i n8n-postgres-cityvision-1 psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" < "$f"
  done
fi

# 10. Importar Workflows no n8n
if [ -d "workflows" ]; then
  echo "Aguardando n8n inicializar para importar workflows..."
  sleep 5
  $DOCKER_CMD exec n8n-n8n-1 n8n import:workflow --separate --input=/tmp/cityvision-workflows || echo "[AVISO] Importação CLI retornou aviso; confira os workflows em http://127.0.0.1:5678."
fi

echo ""
echo "=== Setup concluído! ==="
echo "1. Acesse o n8n em: http://127.0.0.1:5678"
echo "2. Configure a credencial NVIDIA NIM (Base URL: https://integrate.api.nvidia.com/v1, Responses API desativada)."
echo "3. Configure a credencial Postgres (Host: postgres-cityvision, Porta: 5432, DB: $POSTGRES_DB, Usuário: $CITYVISION_APP_USER)."
echo "4. Ative os workflows 02 a 08 antes de testar o 01 (Orquestrador)."
