# Checkpoint — Estado atual do projeto

Última atualização: 2026-12-06 (manutenção do claude-dev-environment, sexta sessão).

## Manutenção do claude-dev-environment (2026-12-06, sexta sessão)

Fora deste repositório, mas registrado aqui por afetar diretamente os pré-requisitos do Memory Bridge (ver "Relação com claude-dev-environment" acima):

- **[FATO VALIDADO]** Obsidian atualizado na máquina via `winget upgrade`: 1.14.4 → 1.15.1. `manifests/tools.json` do `claude-dev-environment` corrigido (`referenceProductVersion` estava desatualizado em `1.14.4.0`).
- **[FATO VALIDADO]** `bootstrap.ps1` do `claude-dev-environment` ganhou `Offer-ObsidianUpdate` (mesmo padrão de catálogo/prompt dos demais tools gerenciados, com re-checagem por caminho de arquivo em vez de `Test-CommandHealth`) — bootstrap bump 7.3 → 7.4. Só validado por sintaxe, não executado de ponta a ponta (sem update pendente no momento do teste, então o caminho de prompt/upgrade real não foi exercitado).
- **[FATO VALIDADO]** `~/.claude/CLAUDE.md` (global) sincronizado para `claude-dev-environment/claude/CLAUDE.md` via `scripts/sync-push.ps1` — resolve divergência de longa data (framing "delegate by default", tabelas de red flags, regra do Playwright) mais as duas notas desta sessão sobre limitação de escopo por projeto do Gemini/Codex.
- **[FATO VALIDADO]** `doctor.ps1` final, rodado de verdade: **28 saudável, 2 avisos, 0 falhas**, exit code 0. Avisos restantes são esperados por design: Python default 3.11.5 (não 3.12, PATH preservado de propósito) e autenticação AGY intencionalmente não inferida.

## Trilha paralela B — CODEX_HOME isola conta completa (2026-12-06, quinta sessão)

- **[FATO VALIDADO]** `CODEX_HOME` apontando para um diretório diferente (persistente, não sob `%TEMP%`) isola a conta Codex **completamente**, incluindo `auth.json` — não só `.config.toml`. Testado: `CODEX_HOME=<dir-novo> codex login status` → `Not logged in`, enquanto a conta real (sem override) continua `Logged in using ChatGPT`. `$HOME\.codex\auth.json` confirmado intocado (mtime igual antes/depois do teste).
- **[FATO VALIDADO]** `CODEX_HOME` sob o diretório temporário do sistema (`%TEMP%`) gera aviso (`Refusing to create helper binaries under temporary dir`) — usar diretório persistente dedicado em uso real, nunca `%TEMP%`.
- **[FATO VALIDADO]** `--profile` é um mecanismo diferente de `CODEX_HOME`: só troca `.config.toml` dentro de um `CODEX_HOME` já fixo (config variant), não isola conta/credencial.

Convenção deste documento: cada item é marcado como **[FATO VALIDADO]** (confirmado nesta sessão, por verificação direta do ambiente) ou **[NÃO VALIDADO]** (informação repassada pelo usuário/checkpoint anterior, ainda não confirmada diretamente, ou pendente de ação).

## Relação com claude-dev-environment (2026-12-06, quarta sessão)

Este projeto é a sequência de [dmacobr/claude-dev-environment](https://github.com/dmacobr/claude-dev-environment) (repositório público do usuário) — bootstrap que provisiona a máquina: instala/atualiza/repara Claude Code, Codex CLI, Google Antigravity CLI, plugins Claude e servidores MCP, sem sincronizar credenciais. Isso explica diversos fatos já registrados abaixo nesta sessão sem explicação na época:

- **[FATO VALIDADO]** Google Antigravity CLI (`agy`) já instalado e autenticado nesta máquina antes desta sessão — provisionado por aquele bootstrap, não por este projeto.
- **[FATO VALIDADO]** Plugins Claude (`caveman`, `superpowers`, `claude-md-management`, `code-simplifier`, `security-guidance`) e servidores MCP (Context7, GitHub, Codex CLI, Gemini CLI, Playwright, DigitalOcean) disponíveis nesta sessão — mesma lista gerenciada pelo bootstrap daquele repositório.
- **[NÃO VALIDADO]** O mecanismo de backup com manifesto SHA256 + `rollback.ps1` em `$HOME\.claude\ai-memory-bridge\backups` (ver checkpoint de 30/11 abaixo) **não** vem dos scripts versionados de `claude-dev-environment` (`export-current.ps1`, `sync-push.ps1` só calculam um SHA256 de comparação do `CLAUDE.md`, não geram esse formato de manifesto) — origem permanece a mesma já registrada: sessão anterior deste próprio projeto, não daquele.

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

## Validação real do fluxo multiagente (2026-12-06, terceira sessão)

- **[FATO VALIDADO]** Claude (`claude-principal`) e Codex CLI (`codex`) gravam e leem registros reais em `memory/entries/` via `scripts/memory-write.ps1`/`memory-read.ps1`, sem obstáculo.
- **[FATO VALIDADO]** Gemini, via **Antigravity** (ferramenta agêntica do Google que compartilha `~/.gemini/`, já autenticada nesta máquina desde antes desta sessão), também grava e é lida com sucesso — mas **só em sessão interativa** (`agy.exe -i`), com humano aprovando a execução do comando na tela. Em modo não-interativo/headless, o Antigravity nega automaticamente qualquer `RunCommand` por design de segurança (`"Print mode: soft-denying tool confirmation"`), independente de `trustedWorkspaces`.
- **[FATO VALIDADO]** O binário `gemini` CLI puro (não o Antigravity) continua bloqueado por dois problemas externos encadeados: exigência de `GOOGLE_CLOUD_PROJECT` (contornada) seguida do erro `#3501` ("You do not have a valid license of this product") — bug conhecido, não resolvido pelo Google, afetando contas pessoais pagas roteadas incorretamente como enterprise. Sem workaround efetivo documentado pela comunidade até a data.
- **[NÃO VALIDADO / ressalva]** A sessão Antigravity usada na validação mostrou "Claude Opus 5.5" na barra de status como modelo da orquestração — então o rótulo `origin_agent: gemini` identifica a ferramenta/slot do projeto, não necessariamente que o texto gerado veio de um modelo Gemini nativo naquele turno. Seleção de modelo dentro do Antigravity não foi investigada (fora do escopo deste repositório).

### Alterações de configuração feitas fora do repositório (autorizadas explicitamente pelo usuário)

- `~/.gemini/.env` criado com `GOOGLE_CLOUD_PROJECT="my-project-17019-logsala"` (projeto Google Cloud criado pelo usuário).
- `~/.gemini/antigravity-cli/settings.json`: adicionado `C:\projetos\universal-ai-agent-memory-bridge` à lista `trustedWorkspaces`. O próprio Antigravity, depois da aprovação interativa do usuário, também adicionou uma entrada em `permissions.allow` para o comando exato aprovado (comportamento automático da ferramenta, não uma ação nossa).
- Nenhuma credencial foi lida, copiada ou exibida nesse processo — só IDs de projeto e caminhos de workspace, que não são segredo.

## Pendências atualizadas após diagnóstico

- ~~Confirmar comportamento real de `CODEX_HOME`~~ — **resolvido** (ver "Trilha paralela B" acima): isola conta completa, incluindo `auth.json`.
- Pesquisar mecanismo de perfil/conta no Gemini CLI, se/quando uma segunda conta Gemini for necessária (não é necessidade atual do projeto).
- Investigar origem dos backups existentes em `$HOME\.claude-account2\backups` antes de autenticar esse perfil (apenas por precaução — não é bloqueio técnico identificado).
- **Autenticação do perfil secundário Claude: PENDENTE, bloqueada pela falta da segunda assinatura Claude Pro.** Retomar (Trilha paralela A) quando a assinatura existir — não bloqueia o resto do Memory Bridge.
