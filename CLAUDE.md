# CLAUDE.md — Instruções de projeto para Claude Code

Este arquivo complementa as instruções globais do usuário (`~/.claude/CLAUDE.md`) e tem precedência sobre elas quando mais específico. Aplica-se somente a este repositório: **Universal AI Agent Memory Bridge**.

## O que é este projeto

Bridge de memória e contexto entre múltiplos agentes de IA: duas contas Claude Pro, OpenAI Codex CLI, Gemini CLI e Obsidian. Ver [README.md](README.md) e [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) para visão completa.

## Estado atual

Projeto em fase de estruturação documental. **Nenhuma integração funcional entre agentes foi implementada.** Antes de assumir que algo existe (script, conector, formato de memória), confira [docs/CHECKPOINT.md](docs/CHECKPOINT.md) e o estado real dos diretórios `agents/`, `config/`, `memory/`, `scripts/`.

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
