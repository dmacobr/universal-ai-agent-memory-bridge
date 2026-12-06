# Roadmap

> Planejamento de alto nível. Datas não são compromissos — apenas sequenciamento lógico. Nenhum item aqui está implementado; ver [CHECKPOINT.md](CHECKPOINT.md) para o estado real.

## Replanejamento (2026-12-06, pós-diagnóstico)

A autenticação do perfil secundário Claude foi **adiada pelo usuário** e deixa de ser pré-requisito das etapas seguintes. O plano anterior tratava "Autenticação e preparação de contas" como Etapa 1 bloqueante; isso foi revisto: autenticação passa a ser uma trilha **paralela e opcional**, e o core do Memory Bridge (formato de memória, adaptadores, auditoria) pode avançar com apenas a conta principal Claude autenticada, usando Codex CLI e Gemini CLI (já autenticados) para validar a troca de agente desde já.

Mecanismos de isolamento confirmados no diagnóstico (ver [CHECKPOINT.md](CHECKPOINT.md)):
- Claude Code: variável `CLAUDE_CONFIG_DIR` (oficial, isolamento completo de credenciais/config/sessão).
- Codex CLI: flag `--profile` (isola config) + variável `CODEX_HOME` (isolaria conta completa — comportamento ainda não testado).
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
- [x] Validar o fluxo manualmente — **parcial, 2026-12-06**: Claude (`claude-principal`) e Codex CLI (`codex`) gravaram e leram registros reais com sucesso em `memory/entries/` (ver `2026-12-06__validacao-fluxo-multiagente__001/002/003.md`), confirmando que a memória é de fato compartilhada entre os dois.
- [ ] **Pendente:** validar Gemini CLI. Ao chamar o binário `gemini` em modo não interativo para este teste, ele tentou abrir um novo fluxo de autenticação OAuth (Code Assist, exige `GOOGLE_CLOUD_PROJECT`) em vez de usar as credenciais já presentes em `~/.gemini/oauth_creds.json`. Interrompido imediatamente — não seguimos o fluxo de login, por regra do projeto. Precisa de decisão/ajuste de configuração do Gemini CLI fora do escopo deste repositório antes de tentar de novo.
- [ ] **Achado a decidir (Etapa 4):** `memory/audit.log` cai na regra genérica `*.log` do `.gitignore` e hoje não é versionado — decidir se o log de auditoria deve ser versionado (contradiz "nunca excluir/perder auditoria") ou é intencionalmente local/efêmero.
- [ ] Perfil secundário Claude entra nesse fluxo **quando autenticado** (trilha paralela, ver Etapa A).

## Etapa 4 — Auditoria

- [ ] Definir formato do log de auditoria (ex.: JSONL append-only em `memory/audit.log`, consistente com `.env.example` já previsto).
- [ ] Garantir que toda escrita feita pelos scripts da Etapa 2 registre entrada de auditoria (quem, quando, o quê, de onde).

## Etapa 5 — Integração com Obsidian (baixo risco primeiro)

- [ ] Criar vault Obsidian apontando diretamente para `memory/` deste repositório (sem plugins, só leitura/edição humana) — opção de menor risco e sem instalação adicional, já que Obsidian está instalado.
- [ ] Avaliar, só depois de validado o uso básico, plugins da comunidade (ex.: Local REST API, Dataview) para automação — exige aprovação explícita antes de instalar qualquer plugin.

## Etapa 6 — Testes e validação

- [ ] Criar testes para os scripts de leitura/escrita de memória em `tests/`.
- [ ] Validar cenário real de alternância entre Claude, Codex e Gemini preservando contexto na memória compartilhada.

## Trilha paralela A — Autenticação do perfil secundário Claude (opcional, não bloqueante)

- [ ] Quando o usuário decidir seguir: autenticar via `CLAUDE_CONFIG_DIR=$HOME\.claude-account2 claude login` (mecanismo oficial, sem copiar credenciais da conta principal).
- [ ] Antes de autenticar, revisar os dois arquivos `.claude.json.backup.*` já existentes em `$HOME\.claude-account2\backups` (origem ainda não identificada) para confirmar que o diretório está no estado esperado.
- [ ] Após autenticado, validar isolamento (sessão/credencial do perfil 2 não aparece no perfil principal e vice-versa).

## Trilha paralela B — Isolamento completo de conta no Codex CLI (opcional)

- [ ] Testar se `CODEX_HOME` distinto por conta isola também `auth.json` (hoje confirmado apenas que `--profile` isola config via `.config.toml`).
- [ ] Só necessário se/quando houver uma segunda conta Codex — não é o caso hoje.

## Fora de escopo por ora

- Qualquer automação de autenticação de contas.
- Qualquer alteração em configuração global do sistema fora deste repositório.
- Backup/rollback fora do mecanismo já existente em `$HOME\.claude\ai-memory-bridge\backups` (reutilizar, não substituir, salvo decisão explícita em contrário).
- Instalação de plugins do Obsidian ou qualquer outra dependência nova sem aprovação explícita.
