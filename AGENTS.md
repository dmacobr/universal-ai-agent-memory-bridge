# AGENTS.md — Instruções para OpenAI Codex CLI

Instruções para qualquer agente operando via Codex CLI neste repositório (**Universal AI Agent Memory Bridge**).

## Contexto do projeto

Bridge de memória e contexto entre duas contas Claude Pro, Codex CLI, Gemini CLI e Obsidian. Objetivo: continuidade de contexto, alternância entre agentes/contas, memória compartilhada e auditoria. Ver [README.md](README.md) e [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

Estado atual: apenas estrutura de diretórios e documentação. Sem integrações funcionais implementadas — confirmar em [docs/CHECKPOINT.md](docs/CHECKPOINT.md) antes de assumir que algum componente existe.

## Regras de segurança (obrigatórias)

- Nunca ler, exibir, copiar ou commitar credenciais, tokens ou arquivos de autenticação (`.env`, `*.token`, `*credentials*`, `*.pem`, `*.key`, configs de conta em `~/.codex`, `~/.claude-account2`, etc.).
- Não executar login/autenticação de contas.
- Não alterar configurações globais do sistema ou de outras ferramentas (Claude, Gemini) a partir deste repositório.
- Não modificar, mover ou excluir arquivos de backup em `$HOME\.claude\ai-memory-bridge\backups`.
- Operações destrutivas (exclusão em massa, reset de histórico, force push) exigem autorização explícita do usuário.

## Regras de trabalho

- Fazer a menor alteração necessária para resolver a tarefa solicitada.
- Não implementar funcionalidades além do que foi explicitamente pedido nesta etapa.
- Documentação do projeto em português do Brasil.
- Preservar o conteúdo do `.gitignore` relativo a segredos; revisar apenas adições pertinentes ao projeto.
- Restringir escritas ao diretório do repositório, salvo autorização explícita em contrário.

## Validação

Sem comandos de build/lint/test definidos ainda (projeto apenas documental nesta fase). Quando scripts forem adicionados, este arquivo deve ser atualizado com os comandos reais encontrados no repositório — nunca assumir `npm`, `pytest` ou equivalentes sem confirmação.

## Git

Commits, push e criação de PRs/repositório remoto só ocorrem sob pedido explícito do usuário.
