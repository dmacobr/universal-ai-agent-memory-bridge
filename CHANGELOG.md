# Changelog

Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.0.0/). Datas no formato AAAA-MM-DD.

## [Não lançado]

### Adicionado
- `docs/GUIA-DE-USO.md`: passo a passo combinado dos dois repositórios (`claude-dev-environment` + este), da máquina nova ao uso diário. Linkado no README deste repo e no README do `claude-dev-environment`.

### Alterado
- Trilha paralela A (autenticação do perfil secundário Claude) marcada explicitamente como **pendente**: bloqueada pela falta da segunda assinatura Claude Pro, retomar quando ela existir.

### Adicionado
- Trilha paralela B concluída: confirmado por teste real que `CODEX_HOME` isola conta Codex completa (incluindo `auth.json`, não só config) — documentado em `docs/CHECKPOINT.md` e `docs/ROADMAP.md`. Achado: usar diretório persistente, nunca `%TEMP%` (gera aviso e pula criação de PATH aliases).

### Adicionado
- Posicionamento explícito deste projeto como sequência de [dmacobr/claude-dev-environment](https://github.com/dmacobr/claude-dev-environment) (camada de provisionamento de máquina): documentado em `README.md`, `docs/ARCHITECTURE.md`, `docs/CHECKPOINT.md` e `CLAUDE.md`. Conecta fatos já observados (Antigravity pré-instalado/autenticado, plugins e MCP servers desta sessão) à origem real deles.

### Adicionado
- `tests/test-memory-scripts.ps1`: suíte de testes sem dependência externa (Pester 3.4.0 disponível na máquina era antigo/inconsistente com evitar nova dependência) para `scripts/memory-write.ps1`/`memory-read.ps1`. 10 casos, roda em diretório temporário isolado, 10 passou/0 falhou. Etapa 6 do roadmap concluída (a validação de alternância real entre os três agentes já tinha sido feita na Etapa 3).

### Adicionado
- Vault Obsidian aberto em `memory/` (sem plugins), primeira parte da Etapa 5 do roadmap. `memory/.obsidian/` já coberto pelo `.gitignore` existente.

### Adicionado
- Esquema v1 finalizado de `memory/audit.log` documentado em `memory/README.md` (campos `timestamp`, `action`, `origin_agent`, `entry_id`, `path`); comentário de "preliminar" removido de `scripts/memory-write.ps1`. Etapa 4 do roadmap concluída com escopo reduzido (fonte de verdade da auditoria já é `memory/entries/`+Git, decisão da Etapa 3).

### Decidido
- `memory/audit.log` não é versionado — decisão explícita (entrada própria no `.gitignore`, não mais efeito colateral do `*.log` genérico). Fonte de verdade da auditoria é `memory/entries/` versionado no Git; `audit.log` é atalho local/efêmero. Documentado em `memory/README.md`, `docs/ARCHITECTURE.md` e `docs/ROADMAP.md`.

### Adicionado
- Validação real e completa do fluxo de memória compartilhada entre os três agentes (Etapa 3 do roadmap concluída): Claude (`claude-principal`), Codex CLI (`codex`) e Gemini via Antigravity (`gemini`, sessão interativa aprovada manualmente) gravaram e leram registros reais em `memory/entries/` com sucesso.
- `~/.gemini/.env` (`GOOGLE_CLOUD_PROJECT`) e `~/.gemini/antigravity-cli/settings.json` (`trustedWorkspaces`) configurados fora do repositório, com autorização explícita, para viabilizar a validação do Gemini.

### Achados / ressalvas
- Binário `gemini` CLI puro continua bloqueado por bug externo do Google (`#3501`, licença), sem workaround — caminho viável foi o Antigravity, e só em sessão interativa (modo headless nega execução de comando por design).
- A sessão Antigravity usada mostrou "Claude Opus 5.5" como modelo da orquestração — `origin_agent: gemini` identifica a ferramenta/slot do projeto, não necessariamente o modelo gerador do texto naquele turno.
- `memory/audit.log` está sendo ignorado pela regra genérica `*.log` do `.gitignore` — decisão sobre versionar ou não fica para a Etapa 4 (auditoria).

### Adicionado (documentação de uso dos scripts)
- `CLAUDE.md`, `AGENTS.md` e `GEMINI.md` documentam o uso dos scripts de memória: quando gravar (convenção, não automação silenciosa), valor correto de `-OriginAgent` por ferramenta (`claude-principal`/`claude-secundario`, `codex`, `gemini`) e exemplos de gravação/consulta. `docs/ROADMAP.md` atualizado (Etapa 3 parcialmente concluída).
- Scripts `scripts/memory-write.ps1` e `scripts/memory-read.ps1` para gravar e consultar registros em `memory/entries/` seguindo o esquema v1 (validação de `OriginAgent`/`Topic`, sequencial automático, parser de front-matter sem dependências externas, log de auditoria preliminar em `memory/audit.log`). `docs/ROADMAP.md` atualizado (Etapa 2 concluída).
- Formato v1 da memória compartilhada implementado em `memory/`: Markdown + front-matter YAML em `memory/entries/`, esquema documentado em `memory/README.md`, primeira entrada de exemplo e estrutura `memory/entries/archive/` para arquivamento manual. `docs/ARCHITECTURE.md` e `docs/ROADMAP.md` atualizados para refletir a decisão.
- Diagnóstico completo de ambiente (versões de CLI, perfis Claude, mecanismos de isolamento `CLAUDE_CONFIG_DIR`/`--profile`/`CODEX_HOME`, estrutura de backups, disponibilidade do Obsidian) registrado em `docs/CHECKPOINT.md`.
- Replanejamento do `docs/ROADMAP.md`: autenticação do perfil secundário Claude passa de bloqueante para trilha paralela opcional; nova sequência prioriza formato de memória em arquivos de texto, scripts mínimos de leitura/escrita e integração Obsidian sem plugins na primeira fase.

### Adicionado (sessão anterior)
- Estrutura inicial de documentação do projeto: `README.md`, `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `.env.example`, `docs/ARCHITECTURE.md`, `docs/CHECKPOINT.md`, `docs/ROADMAP.md`, `docs/SECURITY.md`.
- Revisão do `.gitignore` inicial.
- Push para repositório remoto privado `github.com/dmacobr/universal-ai-agent-memory-bridge`.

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
