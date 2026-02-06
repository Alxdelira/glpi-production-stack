#!/bin/bash

set -e

echo "📦 ============================================"
echo "   GLPI Backup System"
echo "============================================"

# Configurações
BACKUP_DIR="./backups/manual"
DATE=$(date +%Y%m%d_%H%M%S)
RETENTION_DAYS=30

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Criar diretório de backup
mkdir -p ${BACKUP_DIR}

echo -e "${YELLOW}📊 Informações do backup:${NC}"
echo "   Data: $(date '+%Y-%m-%d %H:%M:%S')"
echo "   Diretório: ${BACKUP_DIR}"
echo ""

# Backup do banco de dados
echo -e "${YELLOW}🗄️  Backup do banco de dados MySQL...${NC}"
docker-compose exec -T db mysqldump \
    -u${GLPI_DB_USER} \
    -p${GLPI_DB_PASSWORD} \
    --single-transaction \
    --quick \
    --lock-tables=false \
    --routines \
    --triggers \
    --events \
    ${GLPI_DB_NAME} | gzip -9 > ${BACKUP_DIR}/glpi_db_${DATE}.sql.gz

DB_SIZE=$(du -h ${BACKUP_DIR}/glpi_db_${DATE}.sql.gz | cut -f1)
echo -e "   ${GREEN}✓${NC} Database backup: ${DB_SIZE}"

# Backup dos arquivos do GLPI
echo -e "${YELLOW}📁 Backup dos arquivos GLPI...${NC}"
docker run --rm \
    -v glpi_files:/data \
    -v ${BACKUP_DIR}:/backup \
    alpine tar czf /backup/glpi_files_${DATE}.tar.gz -C /data .

FILES_SIZE=$(du -h ${BACKUP_DIR}/glpi_files_${DATE}.tar.gz | cut -f1)
echo -e "   ${GREEN}✓${NC} Files backup: ${FILES_SIZE}"

# Backup da configuração do GLPI
echo -e "${YELLOW}⚙️  Backup da configuração GLPI...${NC}"
docker run --rm \
    -v glpi_config:/data \
    -v ${BACKUP_DIR}:/backup \
    alpine tar czf /backup/glpi_config_${DATE}.tar.gz -C /data .

CONFIG_SIZE=$(du -h ${BACKUP_DIR}/glpi_config_${DATE}.tar.gz | cut -f1)
echo -e "   ${GREEN}✓${NC} Config backup: ${CONFIG_SIZE}"

# Backup dos plugins
echo -e "${YELLOW}🔌 Backup dos plugins...${NC}"
docker run --rm \
    -v glpi_plugins:/data \
    -v ${BACKUP_DIR}:/backup \
    alpine tar czf /backup/glpi_plugins_${DATE}.tar.gz -C /data .

PLUGINS_SIZE=$(du -h ${BACKUP_DIR}/glpi_plugins_${DATE}.tar.gz | cut -f1)
echo -e "   ${GREEN}✓${NC} Plugins backup: ${PLUGINS_SIZE}"

# Criar arquivo de metadados
echo -e "${YELLOW}📝 Criando arquivo de metadados...${NC}"
cat > ${BACKUP_DIR}/backup_${DATE}.info <<EOF
Backup Information
==================
Date: $(date '+%Y-%m-%d %H:%M:%S')
Timezone: America/Manaus
Hostname: $(hostname)
GLPI Version: $(docker-compose exec -T glpi cat /var/www/html/glpi/version.txt 2>/dev/null || echo "Unknown")

Files:
- glpi_db_${DATE}.sql.gz (${DB_SIZE})
- glpi_files_${DATE}.tar.gz (${FILES_SIZE})
- glpi_config_${DATE}.tar.gz (${CONFIG_SIZE})
- glpi_plugins_${DATE}.tar.gz (${PLUGINS_SIZE})

Docker Images:
$(docker-compose images)
EOF

# Limpeza de backups antigos
echo -e "${YELLOW}🧹 Limpando backups antigos (>${RETENTION_DAYS} dias)...${NC}"
find ${BACKUP_DIR} -name "glpi_*" -type f -mtime +${RETENTION_DAYS} -delete
find ${BACKUP_DIR} -name "backup_*.info" -type f -mtime +${RETENTION_DAYS} -delete

# Resumo
echo ""
echo -e "${GREEN}✅ ============================================${NC}"
echo -e "${GREEN}   Backup concluído com sucesso!${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo -e "${YELLOW}📊 Arquivos criados:${NC}"
ls -lh ${BACKUP_DIR}/*${DATE}*
echo ""
echo -e "${YELLOW}💾 Espaço total usado:${NC}"
du -sh ${BACKUP_DIR}
echo ""