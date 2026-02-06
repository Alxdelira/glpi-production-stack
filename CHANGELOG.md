# Changelog

Todas as mudanças notáveis neste projeto serão documentadas neste arquivo.

O formato é baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.0.0/),
e este projeto adere ao [Semantic Versioning](https://semver.org/lang/pt-BR/).

## [Não Publicado]

### Adicionado
- Suporte a múltiplas instâncias GLPI (clustering)
- Integração com Grafana/Prometheus
- Helm chart para Kubernetes

### Modificado
- Nada ainda

### Corrigido
- Nada ainda

## [1.0.0] - 2024-01-15

### Adicionado
- Configuração inicial do Docker Compose
- Integração com Traefik v2.11
- Suporte a Let's Encrypt automático
- MySQL 8.0 com otimizações de performance
- Redis para cache de sessões
- Scripts de backup automático
- Scripts de deploy e manutenção
- Documentação completa em PT-BR
- Health checks em todos os serviços
- Rate limiting e security headers
- Watchtower para auto-update
- Suporte a timezone America/Manaus
- Middlewares de segurança no Traefik
- Sticky sessions para balanceamento
- Logs centralizados
- Script de monitoramento

### Segurança
- Implementação de security headers
- TLS 1.2+ com ciphers modernos
- Rate limiting por IP
- Network isolation
- Resource limits por container

## [0.2.0] - 2024-01-10

### Adicionado
- Configuração inicial do Traefik
- SSL/TLS com Let's Encrypt
- Dashboard do Traefik protegido

### Modificado
- Estrutura de diretórios reorganizada
- Melhorias na documentação

## [0.1.0] - 2024-01-05

### Adicionado
- Versão inicial com GLPI e MySQL
- Docker Compose básico
- README inicial

---

## Tipos de Mudanças

- `Adicionado` para novas funcionalidades
- `Modificado` para mudanças em funcionalidades existentes
- `Descontinuado` para funcionalidades que serão removidas
- `Removido` para funcionalidades removidas
- `Corrigido` para correção de bugs
- `Segurança` para vulnerabilidades corrigidas

[Não Publicado]: https://github.com/seu-usuario/glpi-production-stack/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/seu-usuario/glpi-production-stack/compare/v0.2.0...v1.0.0
[0.2.0]: https://github.com/seu-usuario/glpi-production-stack/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/seu-usuario/glpi-production-stack/releases/tag/v0.1.0