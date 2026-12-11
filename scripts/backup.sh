#!/usr/bin/env bash
# ==============================================================================
# Script de copias de seguridad automatizadas - CreviPlay (RNF-004)
# Realiza volcados de MariaDB (creviplay_web y creviplay_gitea), respaldo de
# repositorios Gitea y configuraciones de infra/, con retención de 7 días.
# Programación recomendada en cron (Ubuntu Server):
#   0 3 * * * /ruta/al/proyecto/scripts/backup.sh >> /var/log/creviplay-backup.log 2>&1
# ==============================================================================

set -euo pipefail

# Rutas base
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${PROJECT_DIR}/infra/.env"
BACKUP_ROOT="${PROJECT_DIR}/backups"
FECHA="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/${FECHA}"
RETENCION_DIAS=7

# Cargar variables de entorno (.env)
if [[ ! -f "${ENV_FILE}" ]]; then
  echo "[ERROR] No se encontró el archivo de variables: ${ENV_FILE}" >&2
  exit 1
fi

set -a
# shellcheck disable=SC1090
source "${ENV_FILE}"
set +a

mkdir -p "${BACKUP_DIR}"
echo "[INFO] $(date '+%F %T') - Iniciando copia de seguridad en ${BACKUP_DIR}"

# 1. Volcado lógico comprimido de MariaDB (en caliente con --single-transaction)
echo "[INFO] Exportando bases de datos MariaDB..."
docker exec creviplay-db mariadb-dump \
  -u root -p"${MYSQL_ROOT_PASSWORD}" \
  --single-transaction \
  --databases "${MYSQL_WEB_DB}" "${MYSQL_GITEA_DB}" \
  | gzip > "${BACKUP_DIR}/mariadb_${FECHA}.sql.gz"

# 2. Respaldo del volumen de repositorios de Gitea
echo "[INFO] Empaquetando datos de Gitea..."
docker run --rm \
  --volumes-from creviplay-git \
  -v "${BACKUP_DIR}:/backup" \
  alpine:3.20 \
  tar czf "/backup/gitea_${FECHA}.tar.gz" -C / var/lib/gitea

# 3. Respaldo de archivos de configuración de infraestructura (sin incluir .env)
echo "[INFO] Empaquetando configuraciones de infra/..."
tar czf "${BACKUP_DIR}/infra_config_${FECHA}.tar.gz" \
  --exclude="infra/.env" \
  -C "${PROJECT_DIR}" infra/docker-compose.yml infra/nginx infra/dns infra/db

# 4. Rotación automática: eliminar copias con más de 7 días
echo "[INFO] Aplicando política de retención (${RETENCION_DIAS} días)..."
find "${BACKUP_ROOT}" -mindepth 1 -maxdepth 1 -type d -mtime "+${RETENCION_DIAS}" -exec rm -rf {} +

echo "[OK] $(date '+%F %T') - Copia de seguridad completada correctamente."