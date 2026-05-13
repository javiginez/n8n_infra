#!/bin/bash
set -e

echo ""
echo "========================================"
echo "  DEPLOY - Stack de IA Comercial"
echo "========================================"
echo ""

# ------------------------------------------------------------
# Verificar que existe el .env
# ------------------------------------------------------------
if [ ! -f /docker/infra/.env ]; then
  echo "✗ No se encontró /docker/infra/.env"
  echo "  Copiá el template y completalo:"
  echo "  cp /docker/infra/.env.template /docker/infra/.env"
  echo "  nano /docker/infra/.env"
  exit 1
fi

echo "✓ Archivo .env encontrado"

# Cargar variables del .env
export $(grep -v '^#' /docker/infra/.env | grep -v '^$' | xargs)

# ------------------------------------------------------------
# Verificar variables críticas
# ------------------------------------------------------------
echo "Verificando variables críticas..."

VARS_REQUERIDAS=(
  DOMAIN_NAME
  SSL_EMAIL
  CHATWOOT_DOMAIN
  FRONTEND_URL
  SUPABASE_STUDIO_DOMAIN
  SUPABASE_API_DOMAIN
  SUPABASE_PUBLIC_URL
  JWT_SECRET
  ANON_KEY
  SERVICE_ROLE_KEY
)

FALTA_ALGO=0
for VAR in "${VARS_REQUERIDAS[@]}"; do
  if [ -z "${!VAR}" ]; then
    echo "  ✗ Falta: $VAR"
    FALTA_ALGO=1
  else
    echo "  ✓ $VAR"
  fi
done

if [ $FALTA_ALGO -eq 1 ]; then
  echo ""
  echo "Completá las variables faltantes en /docker/infra/.env antes de continuar."
  exit 1
fi

# ------------------------------------------------------------
# Copiar .env a cada servicio
# ------------------------------------------------------------
echo ""
echo "Distribuyendo configuración..."
cp /docker/infra/.env /docker/n8n/.env
cp /docker/infra/.env /docker/chatwoot/.env
cp /docker/infra/.env /docker/supabase/docker/.env
echo "✓ .env distribuido"

# ------------------------------------------------------------
# Copiar docker-compose a cada servicio
# ------------------------------------------------------------
echo "Copiando docker-compose..."
cp /docker/infra/n8n/docker-compose.yml /docker/n8n/docker-compose.yml
cp /docker/infra/chatwoot/docker-compose.yml /docker/chatwoot/docker-compose.yml
cp /docker/infra/supabase/docker-compose.yml /docker/supabase/docker/docker-compose.yml
echo "✓ docker-compose distribuidos"

# ------------------------------------------------------------
# Crear volúmenes y redes necesarias
# ------------------------------------------------------------
echo "Creando volúmenes y redes..."
docker volume create traefik_data 2>/dev/null || true
docker volume create n8n_data 2>/dev/null || true
docker network create n8n_default 2>/dev/null || true
echo "✓ Volúmenes y redes listos"

# ------------------------------------------------------------
# Levantar servicios
# ------------------------------------------------------------
echo ""
echo "Levantando servicios..."

echo "  → Supabase..."
cd /docker/supabase/docker && docker compose up -d
echo "  ✓ Supabase"

echo "  → n8n + Traefik..."
cd /docker/n8n && docker compose up -d
echo "  ✓ n8n"

echo "  → Chatwoot..."
cd /docker/chatwoot && docker compose up -d
echo "  ✓ Chatwoot"

# ------------------------------------------------------------
# Verificación final
# ------------------------------------------------------------
echo ""
echo "========================================"
echo "  ESTADO FINAL"
echo "========================================"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "✓ Deploy completado."
echo ""
echo "  n8n:      https://${SUBDOMAIN}.${DOMAIN_NAME}"
echo "  Chatwoot:  https://${CHATWOOT_DOMAIN}"
echo "  Supabase:  https://${SUPABASE_STUDIO_DOMAIN}"
echo ""
