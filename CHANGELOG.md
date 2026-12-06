# Changelog

Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.0.0/). Datas no formato AAAA-MM-DD.

## [Não lançado]

### Adicionado
- Estrutura inicial de documentação do projeto: `README.md`, `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `.env.example`, `docs/ARCHITECTURE.md`, `docs/CHECKPOINT.md`, `docs/ROADMAP.md`, `docs/SECURITY.md`.
- Revisão do `.gitignore` inicial.

## [2026-11-30] — Checkpoint de ambiente (pré-documentação)

### Adicionado
- Repositório Git local inicializado na branch `main`.
- Diretórios `config/`, `scripts/`, `agents/`, `memory/`, `tests/`, `docs/` criados.
- `.gitignore` inicial com regras de exclusão de segredos e configs locais.
- Perfil secundário Claude criado em `$HOME\.claude-account2` (autenticação pendente).
- Codex CLI e Gemini CLI instalados.
- Rotina de backup seletivo com manifesto SHA256 e script de rollback (`rollback.ps1`) em `$HOME\.claude\ai-memory-bridge\backups`.

### Pendente
- Autenticação do perfil secundário Claude.
- Qualquer integração funcional entre agentes.
