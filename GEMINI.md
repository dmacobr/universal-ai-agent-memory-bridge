# GEMINI.md — Instruções para Gemini CLI

Instruções para qualquer agente operando via Gemini CLI neste repositório (**Universal AI Agent Memory Bridge**).

## Contexto do projeto

Bridge de memória e contexto entre duas contas Claude Pro, Codex CLI, Gemini CLI e Obsidian. Objetivo: continuidade de contexto, alternância entre agentes/contas, memória compartilhada e auditoria. Ver [README.md](README.md) e [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

Estado atual: formato de memória compartilhada (v1) e scripts de leitura/escrita já existem (ver seção "Memória compartilhada" abaixo). Fora isso, confirmar em [docs/CHECKPOINT.md](docs/CHECKPOINT.md) antes de assumir que outro componente existe.

## Memória compartilhada

Use `scripts/memory-write.ps1` e `scripts/memory-read.ps1` (PowerShell 7 — `pwsh`) para gravar e consultar contexto em `memory/entries/`. Esquema completo em [memory/README.md](memory/README.md).

- **Gravação é por convenção, não automação silenciosa.** Grave um registro quando uma análise ou achado relevante para outros agentes/sessões for concluído — não grave trivialidades a cada execução.
- Sempre use `-OriginAgent gemini` ao gravar a partir do Gemini CLI.
- Nunca passe credencial, token ou segredo em `-SessionRef`.
- Exemplo:

```powershell
pwsh ./scripts/memory-write.ps1 -OriginAgent gemini -Topic nome-do-topico `
  -Content 'Resumo da análise ou achado relevante.' -Tags analise
```

- Para consultar contexto de outra sessão/agente antes de uma tarefa:

```powershell
pwsh ./scripts/memory-read.ps1 -Topic nome-do-topico
pwsh ./scripts/memory-read.ps1 -OriginAgent codex -Status all
```

## Regras de segurança (obrigatórias)

- Nunca ler, exibir, copiar ou commitar credenciais, tokens ou arquivos de autenticação (`.env`, `*.token`, `*credentials*`, `*.pem`, `*.key`, configs de conta em `~/.gemini`, `~/.claude-account2`, etc.).
- Não executar login/autenticação de contas.
- Não alterar configurações globais do sistema ou de outras ferramentas (Claude, Codex) a partir deste repositório.
- Não modificar, mover ou excluir arquivos de backup em `$HOME\.claude\ai-memory-bridge\backups`.
- Operações destrutivas exigem autorização explícita do usuário.

## Uso recomendado do Gemini neste projeto

Por convenção definida pelo usuário, o Gemini CLI é usado preferencialmente para leitura de grande contexto e análise ampla (mapeamento de diretórios extensos, resumo de documentação, identificação de padrões distribuídos em múltiplos arquivos). Toda saída do Gemini deve ser verificada contra o repositório real antes de ser incorporada à documentação ou ao código.

## Regras de trabalho

- Fazer a menor alteração necessária para resolver a tarefa solicitada.
- Não implementar funcionalidades além do que foi explicitamente pedido nesta etapa.
- Documentação do projeto em português do Brasil.
- Restringir escritas ao diretório do repositório, salvo autorização explícita em contrário.

## Git

Commits, push e criação de PRs/repositório remoto só ocorrem sob pedido explícito do usuário.
