# Guia de uso — claude-dev-environment + universal-ai-agent-memory-bridge

Guia passo a passo prático. Para arquitetura e decisões, ver [ARCHITECTURE.md](ARCHITECTURE.md); para estado real validado, ver [CHECKPOINT.md](CHECKPOINT.md); para o que falta, ver [ROADMAP.md](ROADMAP.md). Este documento só mostra **como usar o que já existe**.

## Visão geral: os dois repositórios

| Repositório | Papel | Quando usar |
|---|---|---|
| [claude-dev-environment](https://github.com/dmacobr/claude-dev-environment) | Provisiona a máquina: instala/atualiza/repara Claude Code, Codex CLI, Google Antigravity CLI (AGY), plugins, Agent Skills, servidores MCP | Uma vez por máquina nova, e sempre que quiser atualizar/verificar a saúde do ambiente |
| [universal-ai-agent-memory-bridge](https://github.com/dmacobr/universal-ai-agent-memory-bridge) (este repo) | Memória compartilhada entre os agentes (Claude, Codex, Gemini/Antigravity) | No dia a dia, sempre que quiser registrar ou consultar contexto entre sessões/agentes |

O segundo **assume** que o primeiro já rodou e está saudável. Não pula etapa 1 numa máquina nova.

---

## Parte 1 — Provisionar a máquina (`claude-dev-environment`)

### 1.1 Pré-requisitos

- Windows com `winget` disponível (vem por padrão no Windows 10/11 atualizado).
- Conta GitHub (`gh`) pra clonar — ou `git clone` direto pela URL.

### 1.2 Clonar e rodar o bootstrap

```powershell
gh repo clone dmacobr/claude-dev-environment
cd "$env:USERPROFILE\claude-dev-environment"
Set-ExecutionPolicy -Scope Process Bypass -Force
.\scripts\bootstrap.ps1
```

O que esperar:
- Ferramenta ausente → instalada automaticamente (Git, GitHub CLI, Node.js, npm, Python, uv, AWS CLI, **PowerShell 7**, Claude Code, Codex CLI, AGY).
- Ferramenta já instalada → só checagem de saúde.
- Atualização disponível → **pergunta S/N** antes de aplicar (nunca atualiza nem rebaixa sem confirmação).
- **Obsidian** (opcional): instalado/atualizado por melhor esforço — se falhar, só avisa, nunca trava o bootstrap.
- No final, pede login interativo nessa ordem: **1. Claude, 2. Codex, 3. AGY**. Se já estiver logado em alguma, pula. Isso exige você presente na tela — não é silencioso numa máquina nova.

### 1.3 Validar

```powershell
.\scripts\doctor.ps1
```

Só leitura, não altera nada. Reporta `HEALTHY`/`WARN`/`FAILED` por item e um resumo no final. `0 Failures` é o alvo; `Warnings` esperados (ex.: versão de Python diferente de 3.12 se você já tinha outra, autenticação do AGY não inferida por design) não impedem seguir.

### 1.4 (Opcional) Segunda conta Claude

Só necessário se você tem uma segunda assinatura Claude Pro e quer usá-la em paralelo com a principal:

```powershell
.\scripts\ensure-secondary-claude-profile.ps1
```

Isso só cria o diretório (`$HOME\.claude-account2` por padrão) e informa se já tem credencial lá — **nunca loga automaticamente**. Pra autenticar de fato, em outra janela/sessão:

```powershell
$env:CLAUDE_CONFIG_DIR = "$HOME\.claude-account2"
claude login
```

Feche essa sessão (ou desfaça a variável) pra voltar a usar a conta principal na próxima.

---

## Parte 2 — Usar o Memory Bridge (`universal-ai-agent-memory-bridge`)

### 2.1 Clonar

```powershell
gh repo clone dmacobr/universal-ai-agent-memory-bridge
cd "$env:USERPROFILE\universal-ai-agent-memory-bridge"
```

(Ou o caminho que preferir — os scripts resolvem a raiz do repositório automaticamente via `$PSScriptRoot`, não há caminho fixo.)

### 2.2 Entender o esquema (uma vez)

Leia [memory/README.md](../memory/README.md) — define o formato (Markdown + front-matter YAML), convenção de nome de arquivo e ciclo de vida. Resumo rápido: cada registro vira um arquivo em `memory/entries/`, nunca é sobrescrito, arquivamento é manual.

### 2.3 Gravar um registro

**Como Claude** (rodando `pwsh` direto):

```powershell
./scripts/memory-write.ps1 -OriginAgent claude-principal -Topic nome-do-topico `
  -Content 'Resumo da decisão ou descoberta.' -Tags arquitetura,roadmap
```

**Como Codex CLI** — mesma sintaxe, troque só `-OriginAgent codex`. Se for chamado via outro shell/wrapper (não pwsh nativo), passe tags como tokens separados por espaço entre aspas únicas (`-Tags arquitetura roadmap`), nunca com vírgula sem espaço — PowerShell não separa múltiplos valores de um array a partir de uma string crua vinda de outro processo.

**Como Gemini, via Antigravity** — o binário `gemini` CLI puro tem bug externo conhecido (`#3501`, sem fix); o caminho que funciona é o Antigravity, **em sessão interativa** (headless nega execução de comando por design):

```powershell
& "$env:LOCALAPPDATA\antigravity\staging\agy.exe" -i "Execute: pwsh ./scripts/memory-write.ps1 -OriginAgent gemini -Topic nome-do-topico -Content 'Resumo.' -Tags analise"
```

Aprove o prompt de confirmação de comando quando aparecer na tela.

**Nunca** passe credencial/token em `-SessionRef`.

### 2.4 Consultar registros

```powershell
./scripts/memory-read.ps1 -Topic nome-do-topico
./scripts/memory-read.ps1 -OriginAgent codex -Status all
./scripts/memory-read.ps1 -Tag roadmap -IncludeBody
```

`-Topic` casa valor exato (não substring). `-Status` aceita `active` (padrão), `archived` ou `all`.

### 2.5 Abrir o vault Obsidian

No Obsidian: **File → Open folder as vault** → aponte exatamente para a pasta `memory` (não a raiz do repositório). `memory/.obsidian/` é gerado localmente e já cai na regra `.obsidian/` do `.gitignore` — não precisa (nem deve) ser commitado.

### 2.6 Rodar os testes

```powershell
pwsh -NoProfile -File tests/test-memory-scripts.ps1
```

Sem dependência externa, roda isolado em diretório temporário — nunca toca `memory/` real. Termina com `exit 0` (tudo passou) ou `exit 1` (alguma falha), útil pra CI futura.

### 2.7 Auditoria

`memory/audit.log` é gerado a cada escrita (JSONL), mas é **local/efêmero, não versionado** — a fonte de verdade é `memory/entries/` + histórico do Git. Não dependa do `audit.log` sobreviver entre máquinas.

### 2.8 Git: sempre com aprovação explícita

Convenção deste projeto (ver `CLAUDE.md`/`AGENTS.md`/`GEMINI.md`): nenhum agente faz `git commit`/`git push` sem o usuário pedir explicitamente a cada vez. Revise `git status`/`git diff` antes de aprovar.

---

## Parte 3 — Fluxo do dia a dia (exemplo combinado)

1. Máquina já provisionada (Parte 1 feita uma vez). De vez em quando: `cd claude-dev-environment; .\scripts\doctor.ps1` pra conferir saúde; rodar `bootstrap.ps1` de novo quando quiser checar/aplicar atualizações.
2. Trabalhando no dia a dia em qualquer projeto, ao tomar uma decisão relevante ou terminar algo que outro agente/sessão vai precisar saber: grave em `memory/entries/` (2.3) com o `-OriginAgent` certo.
3. Antes de iniciar uma tarefa que depende de contexto anterior (seu ou de outro agente): consulte primeiro (2.4).
4. Quer navegar/editar a memória visualmente, não via linha de comando: abra o vault Obsidian (2.5).
5. Depois de alterar os scripts de memória: rode os testes (2.6) antes de pedir commit.
