# CLAUDE.md — Instruções de projeto para Claude Code

Este arquivo complementa as instruções globais do usuário (`~/.claude/CLAUDE.md`) e tem precedência sobre elas quando mais específico. Aplica-se somente a este repositório: **Universal AI Agent Memory Bridge**.

## O que é este projeto

Bridge de memória e contexto entre múltiplos agentes de IA: duas contas Claude Pro, OpenAI Codex CLI, Gemini CLI e Obsidian. Ver [README.md](README.md) e [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) para visão completa.

**Sequência de [dmacobr/claude-dev-environment](https://github.com/dmacobr/claude-dev-environment).** Aquele repositório é quem instala/atualiza/repara Claude Code, Codex CLI, Google Antigravity CLI, plugins e MCP servers nesta máquina. Este repositório **assume** essa camada já provisionada — nunca instala, atualiza ou repara ferramenta alguma (reforça a regra já existente de "não instalar dependências" abaixo: isso é explicitamente trabalho do outro repositório, não deste).

## Estado atual

Formato de memória compartilhada (v1, Markdown + front-matter YAML) e os scripts de leitura/escrita (`scripts/memory-write.ps1`, `scripts/memory-read.ps1`) já existem — ver seção "Memória compartilhada" abaixo. Fora isso, o restante da integração entre agentes (adaptadores, auditoria formal, alternância de conta) ainda não está implementado. Antes de assumir que algo além disso existe, confira [docs/CHECKPOINT.md](docs/CHECKPOINT.md) e o estado real dos diretórios `agents/`, `config/`.

## Memória compartilhada

Use `scripts/memory-write.ps1` e `scripts/memory-read.ps1` (pwsh) para gravar e consultar contexto em `memory/entries/`. Esquema completo em [memory/README.md](memory/README.md).

- **Gravação é por convenção, não automação silenciosa.** Grave um registro quando uma decisão, descoberta ou mudança de estado relevante para outros agentes/sessões acontecer (ex.: decisão de arquitetura, diagnóstico de ambiente, mudança de plano) — não grave trivialidades a cada resposta.
- Use `-OriginAgent claude-principal` quando a sessão estiver usando o perfil padrão (`$HOME\.claude`), ou `-OriginAgent claude-secundario` quando `CLAUDE_CONFIG_DIR` estiver apontando para `$HOME\.claude-account2`. Se não tiver certeza de qual perfil está ativo, verifique a variável de ambiente `CLAUDE_CONFIG_DIR` antes de gravar.
- Nunca passe credencial, token ou segredo em `-SessionRef`.
- Exemplo:

```powershell
./scripts/memory-write.ps1 -OriginAgent claude-principal -Topic diagnostico-ambiente `
  -Content 'Resumo da decisão ou descoberta relevante.' -Tags arquitetura,roadmap
```

- Para consultar antes de iniciar uma tarefa que depende de contexto de outro agente/sessão:

```powershell
./scripts/memory-read.ps1 -Topic diagnostico-ambiente
./scripts/memory-read.ps1 -OriginAgent codex -Status all
```

## Regras específicas deste repositório

- **Credenciais de contas (Claude conta 2, tokens de Codex/Gemini) nunca são lidas, copiadas, exibidas ou commitadas.** Elas residem fora deste repositório (ex.: `$HOME\.claude-account2`) e devem permanecer lá.
- **Não autenticar contas automaticamente.** Autenticação (`claude login`, `codex login`, `gemini auth`, etc.) é ação do usuário, nunca do agente.
- **Não alterar configurações globais** (`~/.claude/`, `~/.codex/`, `~/.gemini/`, `~/.claude-account2/`) a partir deste repositório sem autorização explícita.
- **Backups seguem manifesto SHA256 com rollback em `$HOME\.claude\ai-memory-bridge\backups`.** Não modificar, mover ou excluir arquivos de backup existentes. Qualquer novo backup deve seguir o mesmo padrão de manifesto.
- **Memória compartilhada (`memory/`) é dado sensível de continuidade de contexto.** Tratar como registro auditável: não sobrescrever silenciosamente, preservar histórico quando possível.
- Escritas via agente devem ficar restritas ao diretório do repositório, exceto quando o usuário autorizar explicitamente operações fora dele (ex.: leitura de verificação em `$HOME`).
- Git: commits, push, criação de repositório remoto e qualquer operação destrutiva (`reset --hard`, `clean -f`, etc.) só ocorrem sob pedido explícito do usuário.

## Convenções

- Documentação do projeto em português do Brasil.
- Diferenciar sempre, nos documentos de estado (`docs/CHECKPOINT.md`), fatos verificados de itens ainda não validados.

## Stack

Ainda não definida (sem código de implementação até o momento). Quando scripts/linguagens forem introduzidos, registrar aqui os comandos de build/lint/test descobertos no repositório.
