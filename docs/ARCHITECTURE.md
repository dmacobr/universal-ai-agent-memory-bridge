# Arquitetura — Universal AI Agent Memory Bridge

> **Nota de status:** este documento descreve a arquitetura **planejada**. Nenhum dos componentes abaixo está implementado ainda — apenas a estrutura de diretórios existe. Ver [CHECKPOINT.md](CHECKPOINT.md) para o que é fato verificado hoje.

## Relação com claude-dev-environment

Este projeto é a camada **seguinte** a [dmacobr/claude-dev-environment](https://github.com/dmacobr/claude-dev-environment) (provisionamento de máquina: instala/atualiza/repara Claude Code, Codex CLI, Google Antigravity CLI, plugins e MCP servers, sem sincronizar credenciais). O Memory Bridge pressupõe essa camada já provisionada e saudável, e não a reimplementa:

```
┌──────────────────────────────────┐
│  claude-dev-environment           │   Camada 0 — provisiona a máquina
│  (instala, atualiza, repara)       │   (fora deste repositório)
└──────────────────┬────────────────┘
                   │ assume já pronto
                   ▼
┌──────────────────────────────────┐
│  universal-ai-agent-memory-bridge │   Camada 1 — memória/contexto
│  (este repositório)                │   compartilhado entre agentes
└──────────────────────────────────┘
```

## Visão geral

O Memory Bridge conecta múltiplos agentes de IA — que hoje não compartilham estado entre si — a uma camada comum de memória e auditoria, sem jamais misturar ou expor as credenciais de cada agente/conta.

```
┌─────────────────┐   ┌─────────────────┐   ┌─────────────┐   ┌─────────────┐
│ Claude Pro (cfg1)│   │ Claude Pro (cfg2)│   │ Codex CLI   │   │ Gemini CLI  │
└────────┬─────────┘   └────────┬─────────┘   └──────┬──────┘   └──────┬──────┘
         │                      │                     │                 │
         └──────────────┬───────┴──────────┬──────────┴────────┬────────┘
                         │                  │                   │
                   (cada agente mantém suas próprias credenciais,
                    fora do repositório, nunca copiadas entre si)
                         │                  │                   │
                         ▼                  ▼                   ▼
                 ┌─────────────────────────────────────────────────┐
                 │           Camada de Memory Bridge                │
                 │  (scripts/ + agents/ + config/ deste repositório)│
                 └───────────────────────┬───────────────────────────┘
                                         │
                      ┌──────────────────┼──────────────────┐
                      ▼                  ▼                  ▼
               ┌─────────────┐   ┌───────────────┐   ┌──────────────┐
               │  memory/    │   │  audit log     │   │  Obsidian    │
               │ (contexto   │   │ (quem, quando, │   │  (consulta/  │
               │ compartilhado)│  │  o quê)        │   │  anotação)   │
               └─────────────┘   └───────────────┘   └──────────────┘
```

## Componentes planejados

### 1. Adaptadores por agente (`agents/`)
Um adaptador por agente/conta, responsável por:
- Ler/escrever contexto no formato comum da memória compartilhada.
- Nunca ter acesso direto às credenciais de outro agente.
- Registrar toda leitura/escrita relevante no log de auditoria.

Agentes previstos: Claude (conta principal), Claude (conta secundária), Codex CLI, Gemini CLI. Obsidian é tratado como consumidor/editor humano da memória, não como agente autônomo.

### 2. Memória compartilhada (`memory/`)
Armazenamento de contexto persistente entre sessões e entre agentes. **Formato v1 decidido e implementado:** arquivos Markdown com front-matter YAML em `memory/entries/` (sem banco de dados nesta fase). Esquema completo, convenção de nome de arquivo e ciclo de vida/arquivamento documentados em [memory/README.md](../memory/README.md). Gravação ainda manual — scripts de leitura/escrita ficam para a próxima etapa (ver [ROADMAP.md](ROADMAP.md)).

### 3. Configuração (`config/`)
Configuração do bridge (mapeamento de agentes, políticas de alternância, caminhos). Não contém segredos — segredos ficam fora do repositório (ver [SECURITY.md](SECURITY.md)) e são referenciados via variáveis de ambiente (`.env`, baseado em [.env.example](../.env.example)).

### 4. Scripts (`scripts/`)
Automação de backup, rollback e possivelmente sincronização de contexto. Hoje existe, fora deste repositório, uma rotina de backup seletivo com manifesto SHA256 e `rollback.ps1` em `$HOME\.claude\ai-memory-bridge\backups` — ainda não integrada ao conteúdo deste diretório.

### 5. Auditoria
Registro de qual agente/conta acessou ou alterou qual parte da memória compartilhada e quando. **Decisão tomada:** a fonte de verdade é `memory/entries/` versionado no Git (front-matter + histórico do Git), não um arquivo de log solto. `memory/audit.log` existe como auxiliar local/efêmero (não versionado, decisão explícita — ver [memory/README.md](../memory/README.md)). Granularidade e formato mais completos de auditoria (se necessários além disso) ficam para decisão futura, sem reabrir essa escolha de fonte de verdade.

### 6. Testes (`tests/`)
Testes automatizados da camada de bridge. Nenhum teste existe ainda.

## Princípios de design

- **Isolamento de credenciais:** cada agente/conta mantém suas próprias credenciais em seu próprio diretório de configuração (ex.: `~/.claude`, `~/.claude-account2`, `~/.codex`, `~/.gemini`). O bridge nunca lê, copia ou centraliza esses segredos.
- **Memória como dado auditável:** toda alteração na memória compartilhada deve ser rastreável a uma origem (agente/conta/sessão).
- **Reversibilidade:** qualquer escrita relevante deve ser recuperável via backup/rollback.
- **Menor privilégio:** cada adaptador de agente só acessa o que precisa da memória compartilhada, não o ambiente de configuração de outros agentes.

## Decisões já tomadas

- **Formato da memória compartilhada (v1):** Markdown + front-matter YAML em `memory/entries/`, sem banco de dados. Ver [memory/README.md](../memory/README.md).
- **Isolamento entre perfis Claude:** variável de ambiente `CLAUDE_CONFIG_DIR` (mecanismo oficial, confirmado em diagnóstico — ver [CHECKPOINT.md](CHECKPOINT.md)).

## Decisões ainda não tomadas

- Mecanismo de alternância entre agentes/contas (CLI unificada, script orquestrador, etc.).
- Formato e granularidade do log de auditoria.
- Forma de integração do Obsidian (plugin, exportação periódica, leitura direta de vault).

Essas decisões serão tratadas nas próximas etapas (ver [ROADMAP.md](ROADMAP.md)) e não devem ser assumidas como resolvidas.
