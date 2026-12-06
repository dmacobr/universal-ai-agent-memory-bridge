# Roadmap

> Planejamento de alto nível. Datas não são compromissos — apenas sequenciamento lógico. Nenhum item aqui está implementado; ver [CHECKPOINT.md](CHECKPOINT.md) para o estado real.

## Replanejamento (2026-12-06, pós-diagnóstico)

A autenticação do perfil secundário Claude foi **adiada pelo usuário** e deixa de ser pré-requisito das etapas seguintes. O plano anterior tratava "Autenticação e preparação de contas" como Etapa 1 bloqueante; isso foi revisto: autenticação passa a ser uma trilha **paralela e opcional**, e o core do Memory Bridge (formato de memória, adaptadores, auditoria) pode avançar com apenas a conta principal Claude autenticada, usando Codex CLI e Gemini CLI (já autenticados) para validar a troca de agente desde já.

Mecanismos de isolamento confirmados no diagnóstico (ver [CHECKPOINT.md](CHECKPOINT.md)):
- Claude Code: variável `CLAUDE_CONFIG_DIR` (oficial, isolamento completo de credenciais/config/sessão).
- Codex CLI: flag `--profile` (isola config) + variável `CODEX_HOME` (isolamento completo de conta, **confirmado** — ver Trilha paralela B).
- Gemini CLI: mecanismo equivalente não identificado; não é necessidade atual do projeto (só há uma conta Gemini).

## Etapa 0 — Documentação e base (concluída, 2026-12-06)

- [x] Criar documentação inicial do projeto (`README.md`, `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `CHANGELOG.md`, `.env.example`, `docs/*`).
- [x] Revisar `.gitignore`.
- [x] Push para repositório remoto privado (`github.com/dmacobr/universal-ai-agent-memory-bridge`).
- [x] Diagnóstico de ambiente (versões, perfis, isolamento, backups, Obsidian).

## Etapa 1 — Formato da memória compartilhada (concluída, 2026-12-06)

- [x] Adotar, na primeira versão, arquivos de texto versionáveis em `memory/` (Markdown com front-matter YAML: origem, agente, timestamp, tópico) em vez de banco local — reduz dependências e facilita diff/revisão no Git.
- [x] Definir esquema mínimo de um registro de memória (origem, timestamp, conteúdo, contexto, tags) — ver [memory/README.md](../memory/README.md).
- [x] Definir política de retenção/expiração (arquivamento manual via `status: archived` + mover para `memory/entries/archive/`, sem exclusão automática na v1).
- [ ] Reavaliar banco local (SQLite) apenas se o volume/consulta justificar, em etapa posterior.

## Etapa 2 — Scripts mínimos de leitura/escrita (`scripts/`) (concluída, 2026-12-06)

- [x] Script PowerShell `scripts/memory-write.ps1`: grava um registro estruturado em `memory/entries/` com metadados de origem (`-OriginAgent`, `-Topic`, `-Content`, `-Tags`, `-SessionRef`, `-Related`), valida `OriginAgent` contra o enum e `Topic` contra o formato slug, calcula o sequencial automaticamente e nunca sobrescreve registro existente.
- [x] Script PowerShell `scripts/memory-read.ps1`: lista/filtra registros por `-OriginAgent`, `-Topic` (exato), `-Tag`, `-Id`, `-Status` (active/archived/all) e `-Since`; parser de front-matter manual (sem dependência de módulo externo, já que PowerShell 7 core não tem `ConvertFrom-Yaml` nativo).
- [x] Cada escrita gera também uma linha de auditoria **preliminar** em `memory/audit.log` (JSONL) — formato final e granularidade completa ficam para a Etapa 4.
- Validação feita em diretório temporário isolado (sintaxe, sequencial, filtros, caminhos de erro) — repositório real não foi alterado pelos testes.

## Etapa 3 — Adaptação dos agentes existentes (`agents/` + `CLAUDE.md`/`AGENTS.md`/`GEMINI.md`)

- [x] Documentar, em cada arquivo de instrução de agente (`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`), como e quando consultar/gravar em `memory/` usando os scripts da Etapa 2 (convenção de uso, não automação silenciosa) — inclui o valor correto de `-OriginAgent` para cada ferramenta (`claude-principal`/`claude-secundario`, `codex`, `gemini`).
- [x] Validar o fluxo manualmente — **concluído, 2026-12-06**: os três agentes gravaram e leram registros reais com sucesso em `memory/entries/` (ver `2026-12-06__validacao-fluxo-multiagente__001/002/003/004.md`), confirmando que a memória é de fato compartilhada entre eles:
  - Claude (`claude-principal`) e Codex CLI (`codex`): via `scripts/memory-write.ps1`/`memory-read.ps1` diretamente, sem obstáculo.
  - Gemini (`gemini`): **não** via o binário `gemini` CLI puro — esse ficou bloqueado por dois problemas externos encadeados, nessa ordem: (1) exigia `GOOGLE_CLOUD_PROJECT` (resolvido criando projeto no Google Cloud e configurando `~/.gemini/.env`); (2) depois disso, retornou erro `#3501` ("You do not have a valid license of this product") — bug conhecido e não resolvido do lado do Google (contas pessoais pagas sendo roteadas como enterprise; sem workaround efetivo documentado na comunidade). Caminho que **funcionou**: **Antigravity** (ferramenta agêntica do Google que já tinha login funcionando nesta máquina, compartilha `~/.gemini/`), em sessão **interativa** (`agy.exe -i`, não via MCP não-interativo) — em modo não-interativo/headless o Antigravity nega automaticamente (`soft-deny`) qualquer execução de comando por design de segurança, então precisa de humano aprovando o prompt na tela pelo menos uma vez por execução.
  - **Ressalva a registrar:** a sessão Antigravity usada mostrou "Claude Opus 5.5" na barra de status como modelo por trás da orquestração daquele turno — ou seja, o rótulo `origin_agent: gemini` aqui identifica a ferramenta/slot (Antigravity, ocupando a posição "Gemini" dos três agentes do projeto), não necessariamente que o texto foi gerado por um modelo Gemini nativo naquele turno específico. Não investigado a fundo (seleção de modelo dentro do Antigravity é configuração do usuário, fora do escopo deste repositório).
- [x] **Decidido, 2026-12-06:** `memory/audit.log` **não** é versionado — decisão explícita (entrada própria no `.gitignore`, não mais efeito colateral do `*.log` genérico), não adiada pra Etapa 4. Razão: a fonte de verdade da auditoria é `memory/entries/` versionado no Git (front-matter + histórico do Git já identifica quem/quando/o quê, de forma mais confiável que um log editável sem rastro). `audit.log` fica como atalho local/efêmero. Documentado em `memory/README.md` e `docs/ARCHITECTURE.md`. A Etapa 4 segue livre para definir granularidade/formato adicional de auditoria, sem reabrir essa escolha de fonte de verdade.
- [ ] Perfil secundário Claude entra nesse fluxo **quando autenticado** (trilha paralela, ver Etapa A).

## Etapa 4 — Auditoria (concluída, 2026-12-06)

- [x] Definir formato do log de auditoria: JSONL append-only em `memory/audit.log`, esquema finalizado (`timestamp`, `action`, `origin_agent`, `entry_id`, `path`) — ver [memory/README.md](../memory/README.md), seção "Auditoria".
- [x] Garantir que toda escrita feita pelos scripts da Etapa 2 registre entrada de auditoria (quem, quando, o quê, de onde) — já implementado em `scripts/memory-write.ps1` desde a Etapa 2, comentário de "preliminar" removido agora que o esquema está fechado.
- Escopo reduzido deliberadamente em relação ao plano original: como a Etapa 3 já decidiu que a fonte de verdade da auditoria é `memory/entries/` versionado no Git (não `audit.log`), não há granularidade adicional a definir aqui — `audit.log` permanece auxiliar local simples, de propósito único (atalho pra escritas recentes).

## Etapa 5 — Integração com Obsidian (baixo risco primeiro)

- [x] Criar vault Obsidian apontando diretamente para `memory/` deste repositório — **concluído, 2026-12-06**: vault aberto em `memory/` (não na raiz do repo — primeira tentativa abriu a pasta errada, corrigida), sem plugins, só leitura/edição humana. `memory/.obsidian/` gerado localmente, já cobertos pela regra genérica `.obsidian/` do `.gitignore` (confirmado: não aparece em `git status`). Registro em `obsidian.json` (`%APPDATA%\obsidian\obsidian.json`, fora do repositório) limpo da entrada fantasma criada pela tentativa errada.
- [ ] Avaliar, só depois de validado o uso básico, plugins da comunidade (ex.: Local REST API, Dataview) para automação — exige aprovação explícita antes de instalar qualquer plugin.
- [x] Obsidian mantido atualizado na máquina (1.14.4 → 1.15.1) e passa a ter checagem de atualização automática no `claude-dev-environment` (ver seção abaixo) — não depende mais de atualização manual.

## Etapa 6 — Testes e validação

- [x] Criar testes para os scripts de leitura/escrita de memória em `tests/` — **concluído, 2026-12-06**: `tests/test-memory-scripts.ps1`, sem dependência externa (decisão: só Pester 3.4.0, antigo, estava disponível na máquina — inconsistente com a filosofia do projeto de evitar dependência nova; optou-se por script de asserção simples). Roda 10 casos em diretório temporário isolado (nunca toca no repositório real): front-matter completo, auditoria, sequencial por tópico (mesmo e diferente), validação de `-OriginAgent`/`-Topic` inválidos, filtros de leitura (tópico exato, tag, ID, agente, Since), `-IncludeBody`, status active/archived/all, e arquivo malformado ignorado com aviso. `pwsh -NoProfile -File tests/test-memory-scripts.ps1` → 10 passou, 0 falhou, exit code 0.
- [x] Validar cenário real de alternância entre Claude, Codex e Gemini preservando contexto na memória compartilhada — já feito na Etapa 3 (validação manual real, não automatizada) com os três agentes gravando/lendo entradas reais.

## Trilha paralela A — Autenticação do perfil secundário Claude (PENDENTE, bloqueada por assinatura)

> **Status: pendente.** Retomar quando a segunda assinatura Claude Pro existir. Até lá, nada aqui é executado.

- [ ] Quando o usuário decidir seguir: autenticar via `CLAUDE_CONFIG_DIR=$HOME\.claude-account2 claude login` (mecanismo oficial, sem copiar credenciais da conta principal).
- [ ] Antes de autenticar, revisar os dois arquivos `.claude.json.backup.*` já existentes em `$HOME\.claude-account2\backups` (origem ainda não identificada) para confirmar que o diretório está no estado esperado.
- [ ] Após autenticado, validar isolamento (sessão/credencial do perfil 2 não aparece no perfil principal e vice-versa).

## Trilha paralela B — Isolamento completo de conta no Codex CLI (concluída, 2026-12-06)

- [x] Testado: `CODEX_HOME` distinto isola **completamente** a conta, incluindo `auth.json` — não é só config. Com `CODEX_HOME` apontando para um diretório novo (persistente, fora de `%TEMP%`), `codex login status` reporta `Not logged in`, sem ler nem vazar o `auth.json` da conta real; a conta real (`$HOME\.codex\auth.json`) ficou intocada (mtime confirmado igual antes/depois). `--profile` continua sendo algo diferente: só troca `.config.toml` *dentro* de um `CODEX_HOME` já fixo, não isola conta.
- **Ressalva encontrada:** `CODEX_HOME` sob `%TEMP%` (ex.: `mktemp -d`) gera aviso (`Refusing to create helper binaries under temporary dir`) e não cria os PATH aliases — para uso real, usar diretório persistente (ex.: `$HOME\.codex-account2`, mesmo padrão já adotado para o perfil secundário Claude), nunca a pasta temporária do sistema.
- Confirma que, se/quando uma segunda conta Codex for necessária, o mecanismo oficial e testado é `CODEX_HOME=<diretório persistente dedicado> codex login` — sem copiar credenciais, mesmo padrão do `CLAUDE_CONFIG_DIR`.

## Manutenção do claude-dev-environment (2026-12-06, concluída)

Fora deste repositório, mas registrada aqui por afetar diretamente os pré-requisitos do Memory Bridge (ver [CHECKPOINT.md](CHECKPOINT.md) para os detalhes completos):

- [x] Obsidian atualizado via `winget upgrade` (1.14.4 → 1.15.1); `manifests/tools.json` corrigido para refletir a versão real.
- [x] `bootstrap.ps1` ganhou `Offer-ObsidianUpdate` (mesmo padrão de prompt/catálogo dos demais tools gerenciados) — bump 7.3 → 7.4. Validado só por sintaxe; caminho de upgrade real não foi exercitado (nada pendente no momento do teste).
- [x] `~/.claude/CLAUDE.md` sincronizado para `claude/CLAUDE.md` do repositório via `sync-push.ps1` — resolve divergência de longa data mais as notas desta sessão sobre limitação de escopo por projeto do Gemini/Codex.
- [x] `doctor.ps1` final: 28 saudável, 2 avisos esperados (Python 3.11 vs. 3.12, auth AGY não inferida por design), 0 falhas.

## Fora de escopo por ora

- Qualquer automação de autenticação de contas.
- Qualquer alteração em configuração global do sistema fora deste repositório.
- Backup/rollback fora do mecanismo já existente em `$HOME\.claude\ai-memory-bridge\backups` (reutilizar, não substituir, salvo decisão explícita em contrário).
- Instalação de plugins do Obsidian ou qualquer outra dependência nova sem aprovação explícita.
