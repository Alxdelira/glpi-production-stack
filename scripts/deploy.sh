#!/bin/bash

set -e

echo "🚀 ============================================"
echo "   GLPI Production Deployment"
echo "============================================"

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Verificar se está no diretório correto
if [ ! -f "docker-compose.yml" ]; then
    echo -e "${RED}❌ Erro: docker-compose.yml não encontrado!${NC}"
    exit 1
fi

# Criar diretórios necessários
echo -e "${YELLOW}📁 Criando estrutura de diretórios...${NC}"
mkdir -p logs/{glpi,mysql,traefik,redis}
mkdir -p backups/{mysql,manual}
mkdir -p traefik/dynamic
mkdir -p config/{glpi,mysql}

# Configurar permissões do acme.json
if [ ! -f "traefik/acme.json" ]; then
    touch traefik/acme.json
fi
chmod 600 traefik/acme.json

# Verificar arquivo .env
if [ ! -f ".env" ]; then
    echo -e "${RED}❌ Erro: arquivo .env não encontrado!${NC}"
    exit 1
fi

# Backup antes de atualizar (se já existir)
if [ "$(docker ps -q -f name=glpi_db)" ]; then
    echo -e "${YELLOW}📦 Criando backup antes da atualização...${NC}"
    ./scripts/backup.sh
fi

# Pull das imagens
echo -e "${YELLOW}⬇️  Baixando imagens Docker...${NC}"
docker-compose pull

# Build e iniciar containers
echo -e "${YELLOW}🔧 Iniciando containers...${NC}"
docker-compose up -d

# Aguardar containers ficarem saudáveis
echo -e "${YELLOW}⏳ Aguardando containers ficarem saudáveis...${NC}"
sleep 15

# Health check
echo ""
echo -e "${YELLOW}🏥 Status dos containers:${NC}"
docker-compose ps

# Verificar logs de erro
echo ""
echo -e "${YELLOW}📋 Verificando logs recentes...${NC}"
docker-compose logs --tail=20 traefik glpi db redis

# Informações finais
echo ""
echo -e "${GREEN}✅ ============================================${NC}"
echo -e "${GREEN}   Deploy concluído com sucesso!${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo -e "🌐 Acesse o GLPI em: ${GREEN}https://$(grep DOMAIN .env | cut -d '=' -f2)${NC}"
echo -e "📊 Dashboard Traefik: ${GREEN}https://traefik.$(grep DOMAIN .env | cut -d '=' -f2)${NC}"
echo ""
echo -e "${YELLOW}📝 Próximos passos:${NC}"
echo "   1. Verifique os logs: docker-compose logs -f"
echo "   2. Configure o GLPI através da interface web"
echo "   3. Configure backups automáticos"
echo ""