<#
.SYNOPSIS
Lê e filtra registros de memória compartilhada.

.DESCRIPTION
Lê arquivos Markdown em memory/entries e, conforme o status, em
memory/entries/archive. O filtro Topic compara o valor exato do campo topic.

.PARAMETER OriginAgent
Filtra pelo valor exato de origin_agent.

.PARAMETER Topic
Filtra pelo valor exato de topic, sem busca por substring.

.PARAMETER Tag
Filtra registros cujo array tags contenha exatamente esta tag.

.PARAMETER Id
Busca o ID exato e ignora os demais filtros.

.PARAMETER Status
Escolhe active, archived ou all. O padrão é active.

.PARAMETER Since
Inclui registros com timestamp igual ou posterior ao valor informado.

.PARAMETER IncludeBody
Inclui o corpo Markdown no campo Body.

.PARAMETER RepoRoot
Raiz do repositório. O padrão é o diretório pai de scripts.

.EXAMPLE
./scripts/memory-read.ps1 -Topic formato-memoria -IncludeBody
#>
[CmdletBinding()]
param(
    [string]$OriginAgent,

    [string]$Topic,

    [string]$Tag,

    [string]$Id,

    [ValidateSet('active', 'archived', 'all')]
    [string]$Status = 'active',

    [string]$Since,

    [switch]$IncludeBody,

    [string]$RepoRoot = (Join-Path $PSScriptRoot '..')
)

$ErrorActionPreference = 'Stop'

function ConvertFrom-MemoryFrontMatter {
    param([string[]]$Lines, [string]$FilePath)

    # Parser mínimo para o subconjunto de YAML gerado por memory-write.ps1;
    # isto não é um parser YAML genérico.
    if ($Lines.Count -lt 2 -or $Lines[0] -ne '---') {
        Write-Warning "Arquivo sem front-matter iniciado por '---'; ignorado: $FilePath"
        return $null
    }

    $closingIndex = -1
    for ($i = 1; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -eq '---') { $closingIndex = $i; break }
    }
    if ($closingIndex -lt 0) {
        Write-Warning "Front-matter sem delimitador final; ignorado: $FilePath"
        return $null
    }

    $fields = @{}
    for ($i = 1; $i -lt $closingIndex; $i++) {
        if ($Lines[$i] -match '^([a-z_]+):\s*(.*)$') {
            $fields[$matches[1]] = $matches[2]
        }
    }

    foreach ($required in @('id', 'origin_agent', 'timestamp', 'topic', 'status')) {
        if (-not $fields.ContainsKey($required)) {
            Write-Warning "Campo obrigatório '$required' ausente; arquivo ignorado: $FilePath"
            return $null
        }
    }

    try {
        $timestamp = [datetime]::Parse($fields['timestamp'], [Globalization.CultureInfo]::InvariantCulture)
        $sessionRef = [string]$fields['session_ref']
        if ($sessionRef.Length -ge 2 -and $sessionRef.StartsWith('"') -and $sessionRef.EndsWith('"')) {
            $sessionRef = $sessionRef.Substring(1, $sessionRef.Length - 2).Replace('\"', '"').Replace('\\', '\')
        }

        $arrays = @{}
        foreach ($key in @('tags', 'related')) {
            $value = [string]$fields[$key]
            if ([string]::IsNullOrWhiteSpace($value) -or $value -eq '[]') {
                $arrays[$key] = @()
            }
            elseif ($value -match '^\[(.*)\]$') {
                $inner = $matches[1].Trim()
                if ($inner.Length -eq 0) { $arrays[$key] = @() }
                else { $arrays[$key] = @($inner -split '\s*,\s*') }
            }
            else {
                Write-Warning "Campo '$key' fora do formato esperado; arquivo ignorado: $FilePath"
                return $null
            }
        }

        $body = ''
        if ($closingIndex + 1 -lt $Lines.Count) {
            $body = $Lines[($closingIndex + 1)..($Lines.Count - 1)] -join "`n"
        }

        return [PSCustomObject]@{
            Id          = [string]$fields['id']
            OriginAgent = [string]$fields['origin_agent']
            SessionRef  = $sessionRef
            Timestamp   = $timestamp
            Topic       = [string]$fields['topic']
            Tags        = [string[]]$arrays['tags']
            Status      = [string]$fields['status']
            Related     = [string[]]$arrays['related']
            Body        = $body
        }
    }
    catch {
        Write-Warning "Front-matter inválido; arquivo ignorado: $FilePath ($($_.Exception.Message))"
        return $null
    }
}

try {
    $root = [System.IO.Path]::GetFullPath($RepoRoot)
    $entriesDir = Join-Path $root 'memory/entries'
    $archiveDir = Join-Path $entriesDir 'archive'
    $directories = switch ($Status) {
        'active' { @($entriesDir) }
        'archived' { @($archiveDir) }
        'all' { @($entriesDir, $archiveDir) }
    }

    $sinceDate = $null
    if (-not [string]::IsNullOrWhiteSpace($Since)) {
        $sinceDate = [datetime]::Parse($Since, [Globalization.CultureInfo]::InvariantCulture)
    }

    $results = @()
    foreach ($directory in $directories) {
        if (-not (Test-Path -LiteralPath $directory -PathType Container)) { continue }
        foreach ($file in (Get-ChildItem -LiteralPath $directory -File -Filter '*.md')) {
            $lines = Get-Content -LiteralPath $file.FullName
            $entry = ConvertFrom-MemoryFrontMatter -Lines $lines -FilePath $file.FullName
            if ($null -eq $entry) { continue }

            if ($Status -ne 'all' -and $entry.Status -ne $Status) { continue }
            if (-not [string]::IsNullOrEmpty($Id)) {
                if ($entry.Id -ne $Id) { continue }
            }
            else {
                if (-not [string]::IsNullOrEmpty($OriginAgent) -and $entry.OriginAgent -ne $OriginAgent) { continue }
                if (-not [string]::IsNullOrEmpty($Topic) -and $entry.Topic -cne $Topic) { continue }
                if (-not [string]::IsNullOrEmpty($Tag) -and $entry.Tags -cnotcontains $Tag) { continue }
                if ($null -ne $sinceDate -and $entry.Timestamp -lt $sinceDate) { continue }
            }

            $relativePath = [System.IO.Path]::GetRelativePath($root, $file.FullName).Replace('\', '/')
            $result = [ordered]@{
                Id          = $entry.Id
                OriginAgent = $entry.OriginAgent
                SessionRef  = $entry.SessionRef
                Timestamp   = $entry.Timestamp
                Topic       = $entry.Topic
                Tags        = $entry.Tags
                Status      = $entry.Status
                Related     = $entry.Related
                Path        = $relativePath
            }
            if ($IncludeBody) { $result['Body'] = $entry.Body }
            $results += [PSCustomObject]$result
        }
    }

    $results | Sort-Object -Property Timestamp
}
catch {
    Write-Error "Falha ao ler registros de memória: $($_.Exception.Message)"
    exit 1
}
