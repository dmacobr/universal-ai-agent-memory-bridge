# Roadmap

> Planejamento de alto nível. Datas não são compromissos — apenas sequenciamento lógico. Nenhum item aqui está implementado; ver [CHECKPOINT.md](CHECKPOINT.md) para o estado real.

## Etapa 0 — Documentação e base (esta etapa, 2026-12-06)

- [x] Criar documentação inicial do projeto (`README.md`, `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `CHANGELOG.md`, `.env.example`, `docs/*`).
- [x] Revisar `.gitignore`.

## Etapa 1 — Autenticação e preparação de contas (depende de aprovação explícita do usuário)

- [ ] Autenticar perfil secundário Claude (`$HOME\.claude-account2`), sem copiar credenciais da conta principal.
- [ ] Validar que Codex CLI e Gemini CLI estão corretamente configurados e autenticados.
- [ ] Confirmar isolamento de credenciais entre todos os agentes/contas.

## Etapa 2 — Definição do formato de memória compartilhada

- [ ] Decidir formato de armazenamento em `memory/` (arquivo estruturado vs. banco local).
- [ ] Definir esquema mínimo de um registro de memória (origem, timestamp, conteúdo, contexto).
- [ ] Definir política de retenção/expiração.

## Etapa 3 — Adaptadores de agente (`agents/`)

- [ ] Especificar interface comum que cada adaptador deve implementar (ler contexto, escrever contexto, reportar auditoria).
- [ ] Implementar adaptador para Claude (conta principal).
- [ ] Implementar adaptador para Claude (conta secundária).
- [ ] Implementar adaptador para Codex CLI.
- [ ] Implementar adaptador para Gemini CLI.

## Etapa 4 — Auditoria

- [ ] Definir formato do log de auditoria.
- [ ] Implementar registro de auditoria em todas as operações de leitura/escrita da memória compartilhada.

## Etapa 5 — Alternância entre agentes/contas

- [ ] Definir mecanismo de alternância (script orquestrador, CLI unificada, ou outro).
- [ ] Garantir que a alternância preserva o contexto corrente na memória compartilhada.

## Etapa 6 — Integração com Obsidian

- [ ] Definir forma de integração (plugin, exportação periódica, leitura direta de vault).
- [ ] Implementar sincronização unidirecional ou bidirecional entre memória compartilhada e vault.

## Etapa 7 — Testes e validação

- [ ] Criar testes automatizados em `tests/` para a camada de bridge.
- [ ] Validar fluxo completo com cenário real de alternância entre dois agentes.

## Fora de escopo por ora

- Qualquer automação de autenticação de contas.
- Qualquer alteração em configuração global do sistema fora deste repositório.
- Backup/rollback fora do mecanismo já existente em `$HOME\.claude\ai-memory-bridge\backups` (reutilizar, não substituir, salvo decisão explícita em contrário).
