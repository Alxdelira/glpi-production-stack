#!/bin/bash

set -e

echo "♻️  ============================================"
echo "   GLPI Restore System"
echo "============================================"

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

BACKUP_DIR="./backups/manual"

# Verificar se há backups disponíveis
if [ ! -d "$BACKUP_DIR" ] || [ -z "$(ls -A $BACKUP_DIR/glpi_db_*.sql.gz 2>/dev/null)" ]; then
    echo -e "${RED}❌ Nenhum backup encontrado em ${BACKUP_DIR}${NC}"
    exit 1
fi

# Listar backups disponíveis
echo -e "${YELLOW}📋 Backups disponíveis:${NC}"
echo ""
select BACKUP in $(ls -t $BACKUP_DIR/glpi_db_*.sql.gz | sed 's/.*glpi_db_\(.*\)\.sql\.gz/\1/'); do
    if [ -n "$BACKUP" ]; then
        break
    fi
done

echo ""
echo -e "${YELLOW}⚠️  ATENÇÃO: Esta operação irá sobrescrever os dados atuais!${NC}"
echo -e "Backup selecionado: ${GREEN}${BACKUP}${NC}"
read -p "Deseja continuar? (yes/no): " -r
echo

if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo "Operação cancelada."
    exit 1
fi

# Parar containers
echo -e "${YELLOW}⏸️  Parando containers...${NC}"
docker-compose stop glpi

# Restaurar banco de dados
echo -e "${YELLOW}🗄️  Restaurando banco de dados...${NC}"
gunzip < ${BACKUP_DIR}/glpi_db_${BACKUP}.sql.gz | docker-compose exec -T db mysql \
    -u${GLPI_DB_USER} \
    -p${GLPI_DB_PASSWORD} \
    ${GLPI_DB_NAME}

echo -e "   ${GREEN}✓${NC} Database restaurado"

# Restaurar arquivos
if [ -f "${BACKUP_DIR}/glpi_files_${BACKUP}.tar.gz" ]; then
    echo -e "${YELLOW}📁 Restaurando arquivos...${NC}"
    docker run --rm \
        -v glpi_files:/data \
        -v ${BACKUP_DIR}:/backup \
        alpine sh -c "rm -rf /data/* && tar xzf /backup/glpi_files_${BACKUP}.tar.gz -C /data"
    echo -e "   ${GREEN}✓${NC} Arquivos restaurados"
fi

# Restaurar configuração
if [ -f "${BACKUP_DIR}/glpi_config_${BACKUP}.tar.gz" ]; then
    echo -e "${YELLOW}⚙️  Restaurando configuração...${NC}"
    docker run --rm \
        -v glpi_config:/data \
        -v ${BACKUP_DIR}:/backup \
        alpine sh -c "rm -rf /data/* && tar xzf /backup/glpi_config_${BACKUP}.tar.gz -C /data"
    echo -e "   ${GREEN}✓${NC} Configuração restaurada"
fi

# Restaurar plugins
if [ -f "${BACKUP_DIR}/glpi_plugins_${BACKUP}.tar.gz" ]; then
    echo -e "${YELLOW}🔌 Restaurando plugins...${NC}"
    docker run --rm \
        -v glpi_plugins:/data \
        -v ${BACKUP_DIR}:/backup \
        alpine sh -c "rm -rf /data/* && tar xzf /backup/glpi_plugins_${BACKUP}.tar.gz -C /data"
    echo -e "   ${GREEN}✓${NC} Plugins restaurados"
fi

# Reiniciar containers
echo -e "${YELLOW}▶️  Reiniciando containers...${NC}"
docker-compose start glpi
docker-compose restart glpi

echo ""
echo -e "${GREEN}✅ ============================================${NC}"
echo -e "${GREEN}   Restore concluído com sucesso!${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""