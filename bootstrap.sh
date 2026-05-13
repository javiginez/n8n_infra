#!/bin/bash
set -e

echo ""
echo "========================================"
echo "  BOOTSTRAP - Stack de IA Comercial"
echo "========================================"
echo ""

# ------------------------------------------------------------
# 1. Actualizar sistema
# ------------------------------------------------------------
echo "[1/6] Actualizando sistema..."
apt-get update -qq && apt-get upgrade -y -qq
echo "✓ Sistema actualizado"

# ------------------------------------------------------------
# 2. Instalar dependencias
# ------------------------------------------------------------
echo "[2/6] Instalando dependencias..."
apt-get install -y -qq curl git nano ufw
echo "✓ Dependencias instaladas"

# ------------------------------------------------------------
# 3. Instalar Docker
# ------------------------------------------------------------
echo "[3/6] Instalando Docker..."
if command -v docker &> /dev/null; then
  echo "✓ Docker ya está instalado, continuando..."
else
  curl -fsSL https://get.docker.com | sh
  systemctl enable docker
  systemctl start docker
  echo "✓ Docker instalado"
fi

# ------------------------------------------------------------
# 4. Crear carpetas necesarias
# ------------------------------------------------------------
echo "[4/6] Creando estructura de carpetas..."
mkdir -p /docker
mkdir -p /local-files
echo "✓ Carpetas creadas"

# ------------------------------------------------------------
# 5. Clonar repositorio de infraestructura
# ------------------------------------------------------------
echo "[5/6] Clonando repositorio..."
if [ -d "/docker/infra/.git" ]; then
  echo "✓ Repositorio ya existe, actualizando..."
  cd /docker/infra && git pull
else
  git clone https://github.com/javiginez/n8n_infra.git /docker/infra
fi
echo "✓ Repositorio listo en /docker/infra"

# ------------------------------------------------------------
# 6. Preparar configuración
# ------------------------------------------------------------
echo "[6/6] Preparando configuración..."
if [ ! -f /docker/infra/.env ]; then
  cp /docker/infra/.env.template /docker/infra/.env
  echo ""
  echo "========================================"
  echo "  ACCIÓN REQUERIDA"
  echo "========================================"
  echo ""
  echo "  Se creó el archivo /docker/infra/.env"
  echo "  Completá todos los valores antes de continuar."
  echo ""
  echo "  Editalo con:"
  echo "  nano /docker/infra/.env"
  echo ""
  echo "  Cuando esté listo, corré:"
  echo "  bash /docker/infra/deploy.sh"
  echo ""
else
  echo "✓ Archivo .env ya existe, continuando..."
  echo ""
  echo "  Para desplegar corré:"
  echo "  bash /docker/infra/deploy.sh"
fi
