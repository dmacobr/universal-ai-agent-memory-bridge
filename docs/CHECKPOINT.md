# Checkpoint — Estado atual do projeto

Última atualização: 2026-12-06.

Convenção deste documento: cada item é marcado como **[FATO VALIDADO]** (confirmado nesta sessão, por verificação direta do ambiente) ou **[NÃO VALIDADO]** (informação repassada pelo usuário/checkpoint anterior, ainda não confirmada diretamente, ou pendente de ação).

## Checkpoint anterior (30/11/2026)

- **[FATO VALIDADO]** Perfil secundário Claude existe em `$HOME\.claude-account2` (diretório confirmado nesta sessão: contém `.claude.json`, `CLAUDE.md`, `settings.json`, `backups/`).
- **[NÃO VALIDADO]** Autenticação do perfil secundário — pendente, conforme relatado. Não foi verificado nesta sessão (não é objetivo inspecionar estado de login de credenciais).
- **[FATO VALIDADO]** Claude CLI principal instalado e disponível no PATH (`claude`).
- **[FATO VALIDADO]** Codex CLI instalado e disponível no PATH (`codex`).
- **[FATO VALIDADO]** Gemini CLI instalado e disponível no PATH (`gemini`).
- **[FATO VALIDADO]** Existe rotina de backup seletivo em `$HOME\.claude\ai-memory-bridge\backups`, com subpastas por timestamp (ex.: `20261130-152506/`), cada uma contendo `manifest.json` e `rollback.ps1`, além de cópias de configs (`CLAUDE.md`, `settings.json`, `settings.local.json`, `config.toml` de diferentes projetos/contas).

## Estado do repositório (verificado nesta sessão, 2026-12-06)

- **[FATO VALIDADO]** Git inicializado, branch `main`, sem remoto configurado.
- **[FATO VALIDADO]** Diretórios `agents/`, `config/`, `docs/`, `memory/`, `scripts/`, `tests/` existem e estavam vazios antes desta etapa.
- **[FATO VALIDADO]** `.gitignore` inicial já existente, cobrindo segredos (`.env`, `*.pem`, `*.key`, `*token*`, `*secrets*`), configs locais de agentes (`.claude/`, `.codex/`, `.gemini/`, `.claude-account*/`), memória privada, backups e artefatos comuns (node_modules, Python, arquivos temporários).
- **[FATO VALIDADO]** Nenhuma funcionalidade de integração entre agentes está implementada (diretórios `agents/`, `scripts/`, `memory/`, `tests/` sem arquivos antes desta etapa).

## Nesta etapa (2026-12-06)

- **[FATO VALIDADO]** Criados: `README.md`, `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `CHANGELOG.md`, `.env.example`, `docs/ARCHITECTURE.md`, `docs/CHECKPOINT.md` (este arquivo), `docs/ROADMAP.md`, `docs/SECURITY.md`.
- **[FATO VALIDADO]** `.gitignore` revisado (ver seção "Revisão do .gitignore" abaixo).
- Nenhum commit, push, autenticação, instalação de dependência ou alteração de configuração global foi realizado, conforme restrição explícita do usuário.

## Revisão do .gitignore

O `.gitignore` inicial já cobria os principais riscos (segredos, configs locais de agentes, backups, memória privada). Nenhuma lacuna de segurança crítica identificada; nenhuma remoção foi feita. Adições nesta etapa: `*.sqlite`, `*.sqlite3`, `*.db` (possível formato futuro de `memory/`) e pastas de editor (`.vscode/`, `.idea/`, `*.swp`).

## Pendências conhecidas (não endereçadas nesta etapa, por restrição explícita)

- Autenticação do perfil secundário Claude (`$HOME\.claude-account2`).
- Definição e implementação de qualquer integração funcional entre agentes.
- Decisões de arquitetura listadas em "Decisões ainda não tomadas" em [ARCHITECTURE.md](ARCHITECTURE.md).
