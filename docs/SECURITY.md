# Segurança

## Princípio central

Nenhuma credencial (senha, token, chave de API, cookie, chave privada) é lida, exibida, registrada em log, armazenada neste repositório ou copiada entre contas/agentes, sob nenhuma circunstância.

## Isolamento entre contas e agentes

- Cada agente/conta mantém suas próprias credenciais em seu próprio diretório de configuração, fora deste repositório:
  - Claude (conta principal): `~/.claude`
  - Claude (conta secundária): `~/.claude-account2`
  - Codex CLI: `~/.codex`
  - Gemini CLI: `~/.gemini`
- **Credenciais nunca são copiadas de uma conta/agente para outra.** A existência de um perfil secundário não implica reaproveitamento de login, token ou sessão da conta principal.
- Autenticação (`login`, `auth`) de qualquer conta/agente é sempre uma ação explícita do usuário, nunca executada automaticamente por um agente.

## O que nunca entra no repositório

Cobertos por `.gitignore`:
- Arquivos `.env` (exceto `.env.example`, que não contém valores reais).
- Arquivos de credenciais (`credentials.json`, `auth.json`, `*.pem`, `*.key`, `*.pfx`, `*.token`, `*secrets*.json`).
- Diretórios de configuração local dos agentes (`.claude/`, `.codex/`, `.gemini/`, `.claude-account*/`).
- Memória privada/sessões (`memory/private/`, `memory/runtime/`, `sessions/`).
- Backups e logs (`backups/`, `logs/`, `*.log`).

Antes de commitar qualquer arquivo, revisar seu conteúdo — mesmo com nome aparentemente inofensivo — para garantir que não contém segredo.

## Backups e rollback

- Backups de configuração seguem manifesto com checksum SHA256, armazenados em `$HOME\.claude\ai-memory-bridge\backups\<timestamp>\`, cada um com `manifest.json` e script `rollback.ps1` dedicado.
- Esse mecanismo de backup é externo a este repositório e **não deve ser modificado, movido ou excluído** por agentes trabalhando neste projeto.
- Qualquer novo backup relacionado a este projeto deve seguir o mesmo padrão (manifesto com checksum + rollback dedicado), nunca sobrescrever um backup existente.

## Operações que exigem autorização explícita do usuário

- Autenticação de qualquer conta/agente.
- Alteração de configuração global do sistema ou de qualquer ferramenta (`~/.claude`, `~/.codex`, `~/.gemini`, `~/.claude-account2`).
- Instalação ou atualização de dependências.
- Qualquer operação destrutiva: exclusão de arquivos fora do controle de versão, `git reset --hard`, `git clean -f`, force push, remoção de branch.
- `git commit`, `git push`, criação de repositório remoto, criação de pull request.
- Qualquer escrita fora do diretório deste repositório.

## Auditoria (planejada)

O projeto prevê um mecanismo de auditoria para registrar qual agente/conta leu ou alterou a memória compartilhada, e quando (ver [ARCHITECTURE.md](ARCHITECTURE.md) e [ROADMAP.md](ROADMAP.md)). Até que esse mecanismo seja implementado, toda alteração relevante deve ser documentada manualmente em [CHANGELOG.md](../CHANGELOG.md) e [CHECKPOINT.md](CHECKPOINT.md).

## Mudanças sensíveis

Qualquer alteração envolvendo autenticação, autorização, criptografia, permissões ou dados sensíveis exige revisão direta e cuidadosa antes de ser aplicada, mesmo quando sugerida por uma ferramenta externa (Codex, Gemini).
