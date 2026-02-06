#!/bin/bash

set -e

echo "🔧 ============================================"
echo "   GLPI Production Stack - Initial Setup"
echo "============================================"
echo ""

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Verificar se está rodando como root
if [ "$EUID" -eq 0 ]; then 
    echo -e "${RED}⚠️  Não execute este script como root!${NC}"
    exit 1
fi

# Verificar dependências
echo -e "${YELLOW}📋 Verificando dependências...${NC}"

command -v docker >/dev/null 2>&1 || {
    echo -e "${RED}❌ Docker não está instalado!${NC}"
    echo "Instale com: curl -fsSL https://get.docker.com | sh"
    exit 1
}

command -v docker-compose >/dev/null 2>&1 || {
    echo -e "${RED}❌ Docker Compose não está instalado!${NC}"
    echo "Instale com: sudo apt-get install docker-compose-plugin"
    exit 1
}

echo -e "${GREEN}✓${NC} Docker $(docker --version | cut -d ' ' -f3)"
echo -e "${GREEN}✓${NC} Docker Compose $(docker-compose --version | cut -d ' ' -f4)"
echo ""

# Criar estrutura de diretórios
echo -e "${YELLOW}📁 Criando estrutura de diretórios...${NC}"

directories=(
    "logs/glpi"
    "logs/mysql"
    "logs/traefik"
    "logs/redis"
    "backups/mysql"
    "backups/manual"
    "traefik/dynamic"
    "config/glpi"
    "config/mysql"
)

for dir in "${directories[@]}"; do
    mkdir -p "$dir"
    echo -e "${GREEN}✓${NC} Criado: $dir"
done

echo ""

# Configurar permissões
echo -e "${YELLOW}🔐 Configurando permissões...${NC}"

# acme.json para Traefik
if [ ! -f "traefik/acme.json" ]; then
    touch traefik/acme.json
    chmod 600 traefik/acme.json
    echo -e "${GREEN}✓${NC} Criado: traefik/acme.json (600)"
fi

# Scripts executáveis
chmod +x scripts/*.sh 2>/dev/null || true
echo -e "${GREEN}✓${NC} Scripts marcados como executáveis"

echo ""

# Verificar arquivo .env
if [ ! -f ".env" ]; then
    echo -e "${YELLOW}📄 Arquivo .env não encontrado${NC}"
    
    if [ -f ".env.example" ]; then
        echo -e "${BLUE}Copiando .env.example para .env...${NC}"
        cp .env.example .env
        echo -e "${GREEN}✓${NC} Arquivo .env criado"
        echo ""
        echo -e "${RED}⚠️  IMPORTANTE: Edite o arquivo .env e configure:${NC}"
        echo "   1. DOMAIN - Seu domínio"
        echo "   2. Todas as senhas (MYSQL_ROOT_PASSWORD, etc)"
        echo "   3. TRAEFIK_DASHBOARD_AUTH"
        echo ""
        echo -e "${YELLOW}Gere o hash do Traefik com:${NC}"
        echo "   echo \$(htpasswd -nb admin sua_senha) | sed -e s/\\\\\\\$/\\\\\\\$\\\\\\\$/g"
        echo ""
        
        read -p "Deseja editar o .env agora? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            ${EDITOR:-nano} .env
        fi
    else
        echo -e "${RED}❌ .env.example não encontrado!${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✓${NC} Arquivo .env já existe"
fi

echo ""

# Verificar configurações do Traefik
echo -e "${YELLOW}🔍 Verificando configurações do Traefik...${NC}"

if [ ! -f "traefik/traefik.yml" ]; then
    echo -e "${RED}❌ traefik/traefik.yml não encontrado!${NC}"
    exit 1
fi

if [ ! -f "traefik/dynamic/middlewares.yml" ]; then
    echo -e "${RED}❌ traefik/dynamic/middlewares.yml não encontrado!${NC}"
    exit 1
fi

echo -e "${GREEN}✓${NC} Arquivos de configuração do Traefik OK"
echo ""

# Validar docker-compose.yml
echo -e "${YELLOW}🔍 Validando docker-compose.yml...${NC}"
if docker-compose config > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} docker-compose.yml válido"
else
    echo -e "${RED}❌ Erro no docker-compose.yml${NC}"
    docker-compose config
    exit 1
fi

echo ""

# Verificar rede Docker
echo -e "${YELLOW}🌐 Verificando configuração de rede...${NC}"
if docker network ls | grep -q "glpi_network"; then
    echo -e "${YELLOW}⚠️  Rede glpi_network já existe${NC}"
else
    echo -e "${GREEN}✓${NC} Rede será criada no primeiro deploy"
fi

echo ""

# Verificar recursos do sistema
echo -e "${YELLOW}💻 Verificando recursos do sistema...${NC}"

# RAM disponível
total_ram=$(free -g | awk '/^Mem:/{print $2}')
if [ "$total_ram" -lt 4 ]; then
    echo -e "${YELLOW}⚠️  RAM disponível: ${total_ram}GB (recomendado: 8GB+)${NC}"
else
    echo -e "${GREEN}✓${NC} RAM disponível: ${total_ram}GB"
fi

# Espaço em disco
disk_space=$(df -h . | awk 'NR==2 {print $4}')
echo -e "${GREEN}✓${NC} Espaço disponível: $disk_space"

# CPU cores
cpu_cores=$(nproc)
echo -e "${GREEN}✓${NC} CPU cores: $cpu_cores"

echo ""

# Resumo
echo -e "${GREEN}✅ ============================================${NC}"
echo -e "${GREEN}   Setup concluído com sucesso!${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo -e "${BLUE}📝 Próximos passos:${NC}"
echo ""
echo "1. Configure o arquivo .env:"
echo "   nano .env"
echo ""
echo "2. Revise as configurações do Traefik:"
echo "   nano traefik/traefik.yml"
echo ""
echo "3. Faça o deploy da stack:"
echo "   ./scripts/deploy.sh"
echo ""
echo "4. Acompanhe os logs:"
echo "   docker-compose logs -f"
echo ""
echo -e "${YELLOW}📚 Documentação completa:${NC}"
echo "   https://github.com/seu-usuario/glpi-production-stack"
echo ""