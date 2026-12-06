# Universal AI Agent Memory Bridge

Projeto para integrar múltiplos agentes de IA (duas contas Claude Pro, OpenAI Codex CLI, Gemini CLI) e o Obsidian em um único fluxo de trabalho, com continuidade de contexto, alternância entre agentes/contas, memória compartilhada e auditoria.

**Repositório:** [github.com/dmacobr/universal-ai-agent-memory-bridge](https://github.com/dmacobr/universal-ai-agent-memory-bridge) (privado)

> **Status:** em fase inicial de estruturação. Nenhuma funcionalidade de integração está implementada ainda. Veja [docs/CHECKPOINT.md](docs/CHECKPOINT.md) para o estado real validado e [docs/ROADMAP.md](docs/ROADMAP.md) para os próximos passos.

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
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Visão arquitetural do bridge, componentes planejados e fluxo de dados |
| [docs/CHECKPOINT.md](docs/CHECKPOINT.md) | Estado atual validado do ambiente e pendências |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Próximas etapas planejadas |
| [docs/SECURITY.md](docs/SECURITY.md) | Regras de segurança e manuseio de credenciais |

## Ambiente

- **SO:** Windows
- **Shell:** PowerShell 7.6.10
- **Controle de versão:** Git (repositório local, branch `main`, sem remoto configurado)

## Regras gerais do projeto

- Nunca copiar ou expor credenciais entre contas/agentes.
- Alterações de configuração global do sistema, autenticação de contas e instalação de dependências exigem autorização explícita e não são feitas automaticamente.
- Backups seguem manifesto SHA256 com rollback dedicado (ver [docs/SECURITY.md](docs/SECURITY.md)).
