# Memória compartilhada — formato (v1)

Implementa a Etapa 1 do [roadmap](../docs/ROADMAP.md): memória em **arquivos de texto versionáveis** (Markdown + front-matter YAML), sem banco de dados nesta fase. Decisão registrada também em [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md).

## Por que texto em vez de banco

- Diffável e revisável no Git — toda mudança de contexto fica no histórico do repositório.
- Sem dependência nova (nenhuma instalação de banco).
- Fácil de ler/editar manualmente por humano ou por qualquer um dos agentes (Claude, Codex, Gemini), sem parser dedicado.
- Migração para banco local (SQLite), se algum dia necessária por volume ou busca, pode ler estes mesmos arquivos como fonte — não é um impeditivo.

## Estrutura de diretórios

```
memory/
├── README.md          # este arquivo — especificação do formato
├── entries/            # registros de memória ativos
│   └── archive/        # registros arquivados manualmente (ver "Ciclo de vida")
├── private/            # dados privados por agente/sessão — ignorado pelo Git (.gitignore)
└── runtime/             # estado efêmero/temporário — ignorado pelo Git (.gitignore)
```

`private/` e `runtime/` já estão listados no `.gitignore` da raiz e não devem conter nada que precise ser compartilhado entre agentes — são escape hatches para estado local que não deve ir pro repositório.

## Convenção de nome de arquivo

```
memory/entries/<AAAA-MM-DD>__<topico-slug>__<sequencial-3-digitos>.md
```

- `AAAA-MM-DD`: data de criação do registro (facilita ordenação cronológica no filesystem).
- `topico-slug`: slug curto em minúsculas, palavras separadas por hífen, sem acentos.
- `sequencial-3-digitos`: `001`, `002`, ... — reinicia por combinação data+tópico, evita colisão quando múltiplos registros do mesmo tópico no mesmo dia.

Exemplo: `2026-12-06__formato-memoria-compartilhada__001.md`

## Esquema do front-matter

Todo arquivo em `memory/entries/` (e `memory/entries/archive/`) começa com front-matter YAML:

```yaml
---
id: 2026-12-06__formato-memoria-compartilhada__001   # igual ao nome do arquivo, sem .md
origin_agent: claude-principal   # claude-principal | claude-secundario | codex | gemini | humano
session_ref: ""                  # opcional — identificador de sessão de origem, nunca um segredo
timestamp: 2026-12-06T00:00:00-03:00   # ISO 8601 com timezone, momento de criação do registro
topic: formato-memoria-compartilhada    # mesmo slug usado no nome do arquivo
tags: [memoria, arquitetura, roadmap]   # lista livre, usada para busca/filtragem manual
status: active                   # active | archived
related: []                      # opcional — lista de outros "id" relacionados
---
```

Campos obrigatórios: `id`, `origin_agent`, `timestamp`, `topic`, `status`.
Campos opcionais: `session_ref`, `tags`, `related`.

### Valores válidos de `origin_agent`

| Valor | Significado |
|---|---|
| `claude-principal` | Claude Code, perfil/conta principal |
| `claude-secundario` | Claude Code, perfil/conta secundário (`CLAUDE_CONFIG_DIR` dedicado) |
| `codex` | OpenAI Codex CLI |
| `gemini` | Gemini CLI |
| `humano` | Registro criado/editado diretamente pelo usuário, sem agente |

### Corpo do arquivo

Markdown livre após o front-matter. Convenção recomendada (não obrigatória): primeira linha do corpo é um resumo de uma frase; o restante detalha contexto, decisões e links para arquivos/commits relevantes do repositório em questão.

## Ciclo de vida / retenção (v1)

- Todo registro novo nasce com `status: active` em `memory/entries/`.
- Não há expiração ou exclusão automática nesta versão.
- Arquivamento é manual: quando um registro deixa de ser contexto relevante no dia a dia, mover o arquivo para `memory/entries/archive/` e atualizar `status: archived` no front-matter. O conteúdo é preservado (nunca excluído) para auditoria/histórico — exclusão definitiva só por decisão explícita do usuário.
- Revisão deste esquema (ex.: adoção de banco local para busca) é tratada como decisão de arquitetura futura, não implementada agora.

## Quem grava aqui

Use `scripts/memory-write.ps1` para gravar e `scripts/memory-read.ps1` para consultar (ver exemplos em `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`). Validado em uso real pelos três agentes do projeto — ver [docs/ROADMAP.md](../docs/ROADMAP.md), Etapa 3.

## Auditoria

A **fonte de verdade** da auditoria é `memory/entries/` versionado no Git: cada registro já carrega `origin_agent`, `timestamp` e `topic` no front-matter, e o histórico do Git preserva quem criou/alterou o quê e quando — de forma mais confiável que um arquivo de log solto, que pode ser editado sem deixar rastro visível.

`memory/audit.log` (gerado por `scripts/memory-write.ps1` a cada escrita) é **auxiliar local e efêmero, não versionado** (ver `.gitignore`) — decisão explícita, não acidente de regra genérica. Serve só de atalho local para ver escritas recentes sem precisar reparsear todos os arquivos de `memory/entries/`.

### Esquema do `audit.log` (v1, finalizado)

Uma linha JSON (JSONL) por escrita, sem indentação:

```json
{"timestamp": "2026-12-06T13:36:44-03:00", "action": "write", "origin_agent": "gemini", "entry_id": "2026-12-06__exemplo__001", "path": "memory/entries/2026-12-06__exemplo__001.md"}
```

| Campo | Significado |
|---|---|
| `timestamp` | Igual ao `timestamp` do registro de memória criado. |
| `action` | Tipo de operação. Hoje só `"write"` (`scripts/memory-write.ps1`). Reservado para futuros valores (ex.: `"archive"`), se algum script vier a automatizar arquivamento. |
| `origin_agent` | Igual ao `origin_agent` do registro. |
| `entry_id` | `id` do registro criado (sem `.md`). |
| `path` | Caminho relativo ao repositório, `/` como separador. |

Só escritas geram linha de auditoria — leitura (`memory-read.ps1`) é operação read-only e não grava nada, nem em `audit.log` nem em qualquer outro lugar. Não há plano de ampliar esse esquema: qualquer detalhe adicional (sessão, tags, corpo) já está no front-matter do próprio registro, que é a fonte de verdade — ver acima.
