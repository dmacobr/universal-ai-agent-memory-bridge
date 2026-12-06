<#
.SYNOPSIS
Cria um registro de memória compartilhada.

.DESCRIPTION
Grava um arquivo Markdown com front-matter YAML em memory/entries e acrescenta
uma linha ao log de auditoria preliminar.

.PARAMETER OriginAgent
Agente que originou o registro: claude-principal, claude-secundario, codex,
gemini ou humano.

.PARAMETER Topic
Slug do tópico em minúsculas, com palavras separadas por hífen.

.PARAMETER Content
Corpo Markdown do registro. Pode ser informado pelo pipeline.

.PARAMETER Tags
Tags opcionais do registro.

.PARAMETER SessionRef
Identificador opcional da sessão de origem. NUNCA informe segredo ou token.

.PARAMETER Related
IDs de outros registros relacionados.

.PARAMETER Date
Data do nome do arquivo, no formato AAAA-MM-DD. O padrão é a data atual.

.PARAMETER Timestamp
Data e hora ISO 8601 com fuso horário. O padrão é o momento atual.

.PARAMETER RepoRoot
Raiz do repositório. O padrão é o diretório pai de scripts.

.EXAMPLE
./scripts/memory-write.ps1 -OriginAgent codex -Topic formato-memoria `
  -Content 'O formato compartilhado usa arquivos Markdown.' -Tags arquitetura
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$OriginAgent,

    [Parameter(Mandatory = $true)]
    [string]$Topic,

    [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
    [string]$Content,

    [string[]]$Tags = @(),

    # NUNCA deve conter segredo ou token.
    [string]$SessionRef = '',

    [string[]]$Related = @(),

    [string]$Date = (Get-Date -Format 'yyyy-MM-dd'),

    [string]$Timestamp = (Get-Date -Format 'yyyy-MM-ddTHH:mm:sszzz'),

    [string]$RepoRoot = (Join-Path $PSScriptRoot '..')
)

begin {
    $ErrorActionPreference = 'Stop'

    function ConvertTo-YamlList {
        param([string[]]$Values)

        if ($null -eq $Values -or $Values.Count -eq 0) {
            return '[]'
        }

        return '[' + ($Values -join ', ') + ']'
    }

    function Write-MemoryEntry {
        param([string]$EntryContent)

    $validAgents = @('claude-principal', 'claude-secundario', 'codex', 'gemini', 'humano')
    if ($OriginAgent -notin $validAgents) {
        throw "OriginAgent inválido: '$OriginAgent'. Valores aceitos: $($validAgents -join ', ')."
    }
    if ($Topic -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
        throw "Topic inválido: '$Topic'. Use um slug em minúsculas com palavras separadas por hífen."
    }
    if ($Date -notmatch '^\d{4}-\d{2}-\d{2}$') {
        throw "Date inválida: '$Date'. Use o formato AAAA-MM-DD."
    }

    try {
        $root = [System.IO.Path]::GetFullPath($RepoRoot)
        $entriesDir = Join-Path $root 'memory/entries'
        if (-not (Test-Path -LiteralPath $entriesDir -PathType Container)) {
            New-Item -ItemType Directory -Path $entriesDir | Out-Null
        }

        $prefix = "${Date}__${Topic}__"
        $maxSequence = 0
        Get-ChildItem -LiteralPath $entriesDir -File -Filter '*.md' | ForEach-Object {
            if ($_.Name.StartsWith($prefix, [System.StringComparison]::Ordinal)) {
                $match = [regex]::Match($_.Name, '^\d{4}-\d{2}-\d{2}__[a-z0-9]+(?:-[a-z0-9]+)*__(\d{3})\.md$')
                if ($match.Success) {
                    $number = [int]$match.Groups[1].Value
                    if ($number -gt $maxSequence) { $maxSequence = $number }
                }
            }
        }

        $sequence = '{0:D3}' -f ($maxSequence + 1)
        $id = "${Date}__${Topic}__${sequence}"
        $filePath = Join-Path $entriesDir "$id.md"
        if (Test-Path -LiteralPath $filePath) {
            throw "O registro '$id' já existe. Nenhum arquivo foi sobrescrito."
        }

        $escapedSessionRef = $SessionRef.Replace('\', '\\').Replace('"', '\"')
        $frontMatter = @(
            '---'
            "id: $id"
            "origin_agent: $OriginAgent"
            "session_ref: `"$escapedSessionRef`""
            "timestamp: $Timestamp"
            "topic: $Topic"
            "tags: $(ConvertTo-YamlList -Values $Tags)"
            'status: active'
            "related: $(ConvertTo-YamlList -Values $Related)"
            '---'
        ) -join "`n"
        $document = $frontMatter + "`n" + $EntryContent
        Set-Content -LiteralPath $filePath -Value $document -Encoding utf8

        # Esquema final v1 do log de auditoria (auxiliar local/efemero, nao
        # e a fonte de verdade — ver secao "Auditoria" em memory/README.md).
        $auditPath = Join-Path $root 'memory/audit.log'
        $relativePath = [System.IO.Path]::GetRelativePath($root, $filePath).Replace('\', '/')
        $auditRecord = [ordered]@{
            timestamp    = $Timestamp
            action       = 'write'
            origin_agent = $OriginAgent
            entry_id     = $id
            path         = $relativePath
        } | ConvertTo-Json -Compress
        Add-Content -LiteralPath $auditPath -Value $auditRecord -Encoding utf8

        $outputPath = $relativePath
        Write-Host "Registro de memória criado: $outputPath"
        [PSCustomObject]@{
            Id          = $id
            Path        = $outputPath
            OriginAgent = $OriginAgent
            Topic       = $Topic
            Tags        = $Tags
            Status      = 'active'
            Timestamp   = [datetime]::Parse($Timestamp)
        }
    }
    catch {
        throw "Falha ao criar registro de memória: $($_.Exception.Message)"
    }
    }
}

process {
    try {
        Write-MemoryEntry -EntryContent $Content
    }
    catch {
        Write-Error $_.Exception.Message
        exit 1
    }
}
