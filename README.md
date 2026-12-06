# Universal AI Agent Memory Bridge

Projeto para integrar múltiplos agentes de IA (duas contas Claude Pro, OpenAI Codex CLI, Gemini CLI) e o Obsidian em um único fluxo de trabalho, com continuidade de contexto, alternância entre agentes/contas, memória compartilhada e auditoria.

**Repositório:** [github.com/dmacobr/universal-ai-agent-memory-bridge](https://github.com/dmacobr/universal-ai-agent-memory-bridge) (privado)

> **Status:** as 6 etapas principais do roadmap estão concluídas — formato de memória, scripts de leitura/escrita, uso real validado pelos três agentes (Claude, Codex, Gemini), auditoria, vault Obsidian e testes automatizados. Só a Trilha paralela A (segunda conta Claude) fica pendente, bloqueada pela falta da assinatura. Veja [docs/CHECKPOINT.md](docs/CHECKPOINT.md) para o estado real validado e [docs/ROADMAP.md](docs/ROADMAP.md) para os próximos passos.

## Relação com o projeto anterior

Este projeto é a **sequência** de [dmacobr/claude-dev-environment](https://github.com/dmacobr/claude-dev-environment): aquele repositório provisiona a máquina (instala/atualiza/repara Claude Code, Codex CLI, Google Antigravity CLI, plugins Claude, Agent Skills e servidores MCP — sem nunca sincronizar credenciais). O Memory Bridge **assume que essa camada já existe e está saudável** e constrói em cima dela a camada de memória/contexto compartilhado entre os agentes. Não reimplementa nem substitui nada do bootstrap — não instala, atualiza ou repara ferramenta alguma.

Vários fatos observados no diagnóstico deste projeto (ver [docs/CHECKPOINT.md](docs/CHECKPOINT.md)) vêm diretamente de lá: Google Antigravity CLI já instalado e autenticado, plugins Claude (`caveman`, `superpowers`, etc.) e os servidores MCP (Context7, GitHub, Codex CLI, Gemini CLI, Playwright, DigitalOcean) disponíveis nesta sessão.

## Objetivo

- Permitir que diferentes agentes (Claude principal, Claude secundário, Codex CLI, Gemini CLI) compartilhem contexto de trabalho sem duplicar esforço.
- Manter memória persistente e auditável entre sessões e entre ferramentas.
- Possibilitar alternância segura entre contas/agentes sem expor ou copiar credenciais.
- Integrar com Obsidian como camada de anotação/consulta humana sobre a memória compartilhada.

## Estrutura do repositório

```
.
├── agents/      # Definições e configurações específicas de cada agente integrado
├── config/      # Configurações do projeto (sem segredos — ver .env.example)
├── docs/        # Documentação detalhada (arquitetura, checkpoint, roadmap, segurança)
├── memory/      # Armazenamento da memória compartilhada entre agentes
├── scripts/     # Scripts de automação, backup e rollback
├── tests/       # Testes automatizados
├── AGENTS.md    # Instruções para o Codex CLI
├── CLAUDE.md    # Instruções para o Claude Code neste repositório
├── GEMINI.md    # Instruções para o Gemini CLI
└── CHANGELOG.md # Histórico de mudanças do projeto
```

## Documentação

| Documento | Conteúdo |
|---|---|
| [docs/GUIA-DE-USO.md](docs/GUIA-DE-USO.md) | **Comece aqui** — passo a passo prático dos dois repositórios, da máquina nova ao uso diário |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Visão arquitetural do bridge, componentes planejados e fluxo de dados |
| [docs/CHECKPOINT.md](docs/CHECKPOINT.md) | Estado atual validado do ambiente e pendências |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Próximas etapas planejadas |
| [docs/SECURITY.md](docs/SECURITY.md) | Regras de segurança e manuseio de credenciais |

## Ambiente

- **SO:** Windows
- **Shell:** PowerShell 7 (`pwsh`) — obrigatório para os scripts de `scripts/` e `tests/`, não funcionam em Windows PowerShell 5.1.
- **Controle de versão:** Git, branch `main`, remoto em `github.com/dmacobr/universal-ai-agent-memory-bridge`.
- **Pré-requisito de máquina:** [dmacobr/claude-dev-environment](https://github.com/dmacobr/claude-dev-environment) v7.3 ou mais recente (é a partir dessa versão que `pwsh` e Obsidian entram como tools gerenciados pelo bootstrap). Numa máquina nova, rode o bootstrap daquele repositório antes de usar este.

## Regras gerais do projeto

- Nunca copiar ou expor credenciais entre contas/agentes.
- Alterações de configuração global do sistema, autenticação de contas e instalação de dependências exigem autorização explícita e não são feitas automaticamente.
- Backups seguem manifesto SHA256 com rollback dedicado (ver [docs/SECURITY.md](docs/SECURITY.md)).
