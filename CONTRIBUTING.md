# Contribuindo para GLPI Production Stack

Primeiramente, obrigado por considerar contribuir para o GLPI Production Stack! 🎉

Este documento fornece diretrizes para contribuir com o projeto.

## 📋 Índice

- [Código de Conduta](#código-de-conduta)
- [Como Posso Contribuir?](#como-posso-contribuir)
- [Guia de Estilo](#guia-de-estilo)
- [Processo de Pull Request](#processo-de-pull-request)
- [Desenvolvimento Local](#desenvolvimento-local)

## 📜 Código de Conduta

Este projeto adere ao [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). Ao participar, espera-se que você mantenha este código.

## 🤝 Como Posso Contribuir?

### Reportando Bugs

Antes de criar um bug report, verifique a lista de issues existentes. Quando criar um bug report, inclua o máximo de detalhes possível:

**Template de Bug Report:**

```markdown
**Descrição do Bug**
Uma descrição clara e concisa do bug.

**Passos para Reproduzir**
1. Vá para '...'
2. Execute '...'
3. Veja o erro

**Comportamento Esperado**
O que você esperava que acontecesse.

**Comportamento Atual**
O que realmente aconteceu.

**Screenshots**
Se aplicável, adicione screenshots.

**Ambiente:**
- SO: [ex: Ubuntu 22.04]
- Docker Version: [ex: 24.0.0]
- Docker Compose Version: [ex: 2.20.0]
- Browser: [ex: Chrome 120]

**Logs**
```
Cole logs relevantes aqui
```

**Contexto Adicional**
Qualquer outra informação sobre o problema.
```

### Sugerindo Melhorias

Enhancement suggestions são bem-vindas! Inclua:

- Descrição clara da funcionalidade
- Caso de uso
- Exemplos de como seria usado
- Possível implementação (se tiver ideia)

### Pull Requests

1. **Fork o Repositório**
2. **Crie uma Branch** (`git checkout -b feature/AmazingFeature`)
3. **Commit suas Mudanças** (`git commit -m 'Add some AmazingFeature'`)
4. **Push para a Branch** (`git push origin feature/AmazingFeature`)
5. **Abra um Pull Request**

## 🎨 Guia de Estilo

### Docker Compose

```yaml
# Bom ✅
services:
  glpi:
    image: glpi/glpi:latest
    container_name: glpi_app
    restart: unless-stopped
    environment:
      - TZ=America/Manaus
      - PHP_MEMORY_LIMIT=1024M

# Evite ❌
services:
  glpi:
    image: "glpi/glpi:latest"
    container_name: "glpi_app"
    restart: "unless-stopped"
```

### Shell Scripts

```bash
# Bom ✅
#!/bin/bash
set -e

echo "Iniciando deploy..."
docker-compose up -d

if [ $? -eq 0 ]; then
    echo "Deploy concluído com sucesso!"
fi

# Evite ❌
#!/bin/bash
echo "Iniciando deploy..."
docker-compose up -d
echo "Deploy concluído!"
```

### Documentação

- Use Markdown para documentação
- Inclua exemplos práticos
- Mantenha linguagem clara e objetiva
- Use emojis para melhor legibilidade (opcional)

### Commits

Siga a convenção [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: adiciona suporte a PostgreSQL
fix: corrige erro de permissão no acme.json
docs: atualiza guia de instalação
style: formata docker-compose.yml
refactor: reorganiza estrutura de diretórios
test: adiciona testes para backup script
chore: atualiza dependências
```

## 🔄 Processo de Pull Request

1. **Certifique-se** que o código passa em todos os testes
2. **Atualize** a documentação conforme necessário
3. **Adicione** testes se aplicável
4. **Atualize** o CHANGELOG.md
5. **Descreva** suas mudanças detalhadamente no PR

### Checklist do PR

```markdown
- [ ] Código testado localmente
- [ ] Documentação atualizada
- [ ] CHANGELOG.md atualizado
- [ ] Commit messages seguem convenção
- [ ] Não quebra funcionalidades existentes
- [ ] Adiciona testes se necessário
```

## 💻 Desenvolvimento Local

### Pré-requisitos

```bash
# Docker
docker --version  # >= 20.10

# Docker Compose
docker-compose --version  # >= 2.0

# Git
git --version

# Ferramentas opcionais
shellcheck  # Para validar scripts shell
yamllint    # Para validar YAML
```

### Setup do Ambiente

```bash
# 1. Clone o repositório
git clone https://github.com/Alxdelira/glpi-production-stack.git
cd glpi-production-stack

# 2. Crie branch de desenvolvimento
git checkout -b dev/minha-feature

# 3. Configure ambiente
cp .env.example .env
# Edite .env com configurações de desenvolvimento

# 4. Execute setup
./scripts/setup.sh

# 5. Inicie stack
docker-compose up -d

# 6. Acompanhe logs
docker-compose logs -f
```

### Testando Mudanças

```bash
# Validar YAML
yamllint docker-compose.yml

# Validar scripts shell
shellcheck scripts/*.sh

# Testar configuração
docker-compose config

# Testar deploy
./scripts/deploy.sh

# Testar backup/restore
./scripts/backup.sh
./scripts/restore.sh
```

### Estrutura de Testes

```bash
tests/
├── unit/           # Testes unitários
├── integration/    # Testes de integração
└── e2e/           # Testes end-to-end
```

## 📝 Documentação

Ao adicionar novas features, atualize:

- README.md - Visão geral
- docs/INSTALLATION.md - Guia de instalação
- docs/CONFIGURATION.md - Guia de configuração
- docs/MAINTENANCE.md - Guia de manutenção
- CHANGELOG.md - Log de mudanças

## ❓ Dúvidas?

- Abra uma [Issue](https://github.com/Alxdelira/glpi-production-stack/issues)
- Envie email para: alx.delira@gmail.com

## 🙏 Agradecimentos

Obrigado por contribuir para tornar o GLPI Production Stack melhor! 🚀