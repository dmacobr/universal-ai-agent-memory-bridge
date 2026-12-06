# AGENTS.md — Instruções para OpenAI Codex CLI

Instruções para qualquer agente operando via Codex CLI neste repositório (**Universal AI Agent Memory Bridge**).

## Contexto do projeto

Bridge de memória e contexto entre duas contas Claude Pro, Codex CLI, Gemini CLI e Obsidian. Objetivo: continuidade de contexto, alternância entre agentes/contas, memória compartilhada e auditoria. Ver [README.md](README.md) e [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

Estado atual: formato de memória compartilhada (v1) e scripts de leitura/escrita já existem (ver seção "Memória compartilhada" abaixo). Fora isso, confirmar em [docs/CHECKPOINT.md](docs/CHECKPOINT.md) antes de assumir que outro componente existe.

## Memória compartilhada

Use `scripts/memory-write.ps1` e `scripts/memory-read.ps1` (PowerShell 7 — `pwsh`) para gravar e consultar contexto em `memory/entries/`. Esquema completo em [memory/README.md](memory/README.md).

- **Gravação é por convenção, não automação silenciosa.** Grave um registro quando produzir uma decisão, implementação ou descoberta relevante para outros agentes/sessões — não grave trivialidades a cada execução.
- Sempre use `-OriginAgent codex` ao gravar a partir do Codex CLI.
- Nunca passe credencial, token ou segredo em `-SessionRef`.
- Exemplo:

```powershell
pwsh ./scripts/memory-write.ps1 -OriginAgent codex -Topic nome-do-topico `
  -Content 'Resumo do que foi feito ou decidido.' -Tags implementacao
```

- Para consultar contexto de outra sessão/agente antes de uma tarefa:

```powershell
pwsh ./scripts/memory-read.ps1 -Topic nome-do-topico
pwsh ./scripts/memory-read.ps1 -OriginAgent claude-principal -Status all
```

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
