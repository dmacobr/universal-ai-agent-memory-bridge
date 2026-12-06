---
id: 2026-12-06__formato-memoria-compartilhada__001
origin_agent: claude-principal
session_ref: ""
timestamp: 2026-12-06T00:00:00-03:00
topic: formato-memoria-compartilhada
tags: [memoria, arquitetura, roadmap]
status: active
related: []
---

Definido o formato v1 da memória compartilhada: Markdown + front-matter YAML em `memory/entries/`, sem banco de dados.

Decisão tomada na Etapa 1 do roadmap, após diagnóstico de ambiente que confirmou que a autenticação do perfil secundário Claude não bloqueia o avanço do projeto. Ver `memory/README.md` para o esquema completo (campos obrigatórios/opcionais, convenção de nome de arquivo, ciclo de vida) e `docs/ARCHITECTURE.md` / `docs/ROADMAP.md` para o contexto arquitetural.

Próximos passos previstos: scripts de leitura/escrita (`scripts/memory-write.ps1`, `scripts/memory-read.ps1`) e convenção de uso documentada em `CLAUDE.md`/`AGENTS.md`/`GEMINI.md` (Etapas 2 e 3 do roadmap).
