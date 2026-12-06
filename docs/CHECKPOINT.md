# Checkpoint — Estado atual do projeto

Última atualização: 2026-12-06 (diagnóstico de ambiente, segunda sessão).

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

## Pendências conhecidas (etapa 2026-12-06, primeira sessão)

- Autenticação do perfil secundário Claude (`$HOME\.claude-account2`).
- Definição e implementação de qualquer integração funcional entre agentes.
- Decisões de arquitetura listadas em "Decisões ainda não tomadas" em [ARCHITECTURE.md](ARCHITECTURE.md).

> **Atualização (sessão de diagnóstico, 2026-12-06):** a autenticação do perfil secundário foi formalmente adiada pelo usuário e não bloqueia as próximas etapas. Ver seção "Diagnóstico de ambiente" abaixo.

## Diagnóstico de ambiente (2026-12-06, segunda sessão)

Diagnóstico read-only. Nenhuma credencial foi lida/exibida, nenhuma autenticação executada, nenhum backup alterado, nenhuma dependência instalada.

### 1. Instalação e versões

- **[FATO VALIDADO]** Claude Code: `2.1.238`.
- **[FATO VALIDADO]** Codex CLI: `codex-cli 0.172.0`.
- **[FATO VALIDADO]** Gemini CLI: `0.9.0`.
- **[FATO VALIDADO]** Git: `2.55.0.windows.3`.
- **[FATO VALIDADO]** PowerShell: `7.6.10` (confirma valor já registrado no README).

### 2. Perfis Claude (principal e secundário)

- **[FATO VALIDADO]** Perfil principal (`$HOME\.claude`) contém `.credentials.json` — indica conta autenticada. Contém também `settings.json`, `CLAUDE.md`, histórico, sessões, plugins, backups locais, etc.
- **[FATO VALIDADO]** Perfil secundário (`$HOME\.claude-account2`) **não contém** `.credentials.json` — consistente com "autenticação pendente". Contém `.claude.json`, `settings.json`, `CLAUDE.md` e uma pasta `backups/` com dois arquivos `.claude.json.backup.<timestamp>`.
- **[NÃO VALIDADO]** Origem dos dois backups de `.claude.json` em `$HOME\.claude-account2\backups` não foi investigada (fora do escopo deste diagnóstico — não é objetivo abrir/interpretar o conteúdo). Registrar como ponto de atenção antes de autenticar esse perfil: confirmar que esse diretório está no estado esperado.
- **[NÃO VALIDADO/FORA DE ESCOPO]** Estado de login real (token válido ou expirado) do perfil principal não foi testado (exigiria chamada autenticada à API).

### 3. Mecanismos de isolamento e alternância entre perfis

- **[FATO VALIDADO]** Claude Code tem mecanismo oficial único para múltiplos perfis: variável de ambiente `CLAUDE_CONFIG_DIR`, que redireciona onde o CLI lê/escreve config, credenciais e sessões. Confirmado via consulta à documentação oficial do Claude Code. Isolamento de credenciais entre dois valores distintos de `CLAUDE_CONFIG_DIR` é completo (sem estado global compartilhado documentado).
  - **[NÃO VALIDADO]** A documentação genérica indica default do Windows em `%APPDATA%\Claude`, mas nesta máquina o diretório realmente em uso é `C:\Users\Dell\.claude` (mesmo padrão do Linux/macOS). Divergência registrada, não investigada a fundo — não bloqueia o uso de `CLAUDE_CONFIG_DIR`, que funciona independente do default.
  - O diretório `$HOME\.claude-account2` já criado manualmente pelo usuário é compatível com esse mecanismo: pode ser apontado diretamente via `CLAUDE_CONFIG_DIR=$HOME\.claude-account2 claude ...`, sem necessidade de recriação.
- **[FATO VALIDADO]** Codex CLI tem mecanismo oficial de perfis: flag `-p/--profile <CONFIG_PROFILE_V2>`, que aplica `$CODEX_HOME/<nome>.config.toml` sobre a config base. Isso isola apenas **configuração**, não necessariamente autenticação (`auth.json` fica em `$CODEX_HOME`, compartilhado entre profiles do mesmo `$CODEX_HOME`). Para isolar também a conta autenticada, seria necessário variável `CODEX_HOME` apontando para diretório distinto por conta (mencionada no help do CLI, comportamento não testado nesta sessão).
- **[NÃO VALIDADO]** Gemini CLI: nenhuma flag de perfil/conta encontrada em `gemini --help`. Mecanismo equivalente a `CLAUDE_CONFIG_DIR`/`CODEX_HOME` não identificado nesta sessão — pendente de pesquisa antes de planejar alternância multi-conta no Gemini (hoje o projeto não exige segunda conta Gemini, então não é bloqueante).

### 4. Estrutura de backups e rollback

- **[FATO VALIDADO]** Backup central em `$HOME\.claude\ai-memory-bridge\backups\20261130-152506\`: contém `manifest.json` (lista de arquivos originais, caminho do backup, hash SHA256 e tamanho em bytes) e `rollback.ps1` (script que valida o hash SHA256 de cada backup antes de restaurar, e falha com erro se houver divergência — `throw "Backup hash mismatch..."`). Mecanismo é íntegro e seguro (verifica integridade antes de restaurar).
- **[FATO VALIDADO]** O manifesto cobre configs de múltiplas ferramentas e múltiplos projetos: `~/.claude/settings.json`, `~/.claude/CLAUDE.md`, `~/.codex/config.toml`, `~/.gemini/settings.json`, além de configs locais de projetos (`Tersis`, `gabi`).
- **[FATO VALIDADO]** Esse mecanismo é **externo a este repositório** e genérico (não específico ao Memory Bridge) — hoje cobre configs do sistema do usuário, não a memória compartilhada deste projeto.
- Nenhum arquivo de backup foi modificado, movido ou lido em detalhe (apenas cabeçalho do manifesto e do script, sem conteúdo sensível).

### 5. Disponibilidade do Obsidian e integração possível

- **[FATO VALIDADO]** Obsidian instalado (`$HOME\AppData\Local\Programs\Obsidian`, versão do pacote `1.15.1`).
- **[FATO VALIDADO]** Dois vaults registrados no momento (`obsidian.json`): `C:\projetos\Tersis` e `C:\projetos\gabi`. **Nenhum vault dedicado a este projeto existe ainda.**
- **[NÃO VALIDADO]** Plugins instalados nesses vaults não foram inspecionados (fora de escopo — não é objetivo abrir vaults de outros projetos).
- Mecanismos de integração possíveis (nenhum testado, apenas levantamento para decisão futura):
  - Vault dedicado apontando direto para `memory/` do repositório (sem plugin, menor risco, leitura/edição manual).
  - Plugins da comunidade Obsidian (ex.: Local REST API, Advanced URI, Dataview) para automação — exigem instalação de plugin, fora do escopo autorizado nesta etapa.

### 6. Estratégia de compartilhamento de contexto entre os três agentes

- Nenhuma estratégia implementada ainda. Proposta de abordagem incremental na seção "Nova proposta de implementação" do [ROADMAP.md](ROADMAP.md), priorizando arquivos texto versionáveis (sem banco de dados na primeira fase) para reduzir risco e dependências.

## Pendências atualizadas após diagnóstico

- Confirmar comportamento real de `CODEX_HOME` para isolamento completo de conta no Codex CLI (não apenas config via `--profile`).
- Pesquisar mecanismo de perfil/conta no Gemini CLI, se/quando uma segunda conta Gemini for necessária (não é necessidade atual do projeto).
- Investigar origem dos backups existentes em `$HOME\.claude-account2\backups` antes de autenticar esse perfil (apenas por precaução — não é bloqueio técnico identificado).
- Autenticação do perfil secundário Claude: **adiada pelo usuário, não bloqueia o desenvolvimento do Memory Bridge.**
