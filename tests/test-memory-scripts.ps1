<#
.SYNOPSIS
Testa memory-write.ps1 e memory-read.ps1 sem dependências externas.

.DESCRIPTION
Cada caso usa uma raiz temporária isolada. O runner executa todos os casos,
exibe PASS/FAIL por caso e termina com código diferente de zero se houver falha.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$writerPath = Join-Path $repoRoot 'scripts/memory-write.ps1'
$readerPath = Join-Path $repoRoot 'scripts/memory-read.ps1'
$tempRoot = Join-Path ([IO.Path]::GetTempPath()) "memory-scripts-test-$([guid]::NewGuid().ToString('N'))"
$script:passed = 0
$script:failed = 0
$script:caseRoot = $null
$script:fixedDate = '2026-01-02'

function Test-Case {
    param([Parameter(Mandatory)][string]$Name, [Parameter(Mandatory)][scriptblock]$Body)
    try {
        & $Body
        $script:passed++
        Write-Output "[PASS] $Name"
    }
    catch {
        $script:failed++
        Write-Output "[FAIL] ${Name}: $($_.Exception.Message)"
    }
}

function Assert-Equal {
    param([object]$Actual, [object]$Expected, [string]$Message)
    if ($Actual -cne $Expected) { throw "$Message (esperado '$Expected'; recebido '$Actual')." }
}

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}

function New-TestRoot {
    $script:caseRoot = Join-Path $script:tempRoot ([guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path (Join-Path $script:caseRoot 'memory/entries/archive') -Force | Out-Null
}

function Invoke-Writer {
    param(
        [string]$Topic = 'teste-basico', [string]$Content = 'Corpo de teste.',
        [string[]]$Tags = @(), [string[]]$Related = @(),
        [string]$Date = '2026-01-02', [string]$Timestamp = '2026-01-02T10:30:00-03:00',
        [string]$OriginAgent = 'codex'
    )
    # Chamada direta necessária para que [string[]] receba os arrays completos.
    & $script:writerPath -OriginAgent $OriginAgent -Topic $Topic -Content $Content `
        -Tags $Tags -Related $Related -SessionRef 'sessao-local' `
        -Date $Date -Timestamp $Timestamp -RepoRoot $script:caseRoot | Out-Null
}

function Invoke-InvalidWriter {
    param([string]$OriginAgent = 'codex', [string]$Topic = 'teste-invalido')
    $qWriter = "'" + $script:writerPath.Replace("'", "''") + "'"
    $qRoot = "'" + $script:caseRoot.Replace("'", "''") + "'"
    $qAgent = "'" + $OriginAgent.Replace("'", "''") + "'"
    $qTopic = "'" + $Topic.Replace("'", "''") + "'"
    $command = "& $qWriter -OriginAgent $qAgent -Topic $qTopic -Content 'invalido' -RepoRoot $qRoot"
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
    $output = & pwsh -NoLogo -NoProfile -NonInteractive -EncodedCommand $encoded 2>&1
    [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = ($output -join "`n") }
}

function Invoke-Reader {
    param([string[]]$Arguments = @())
    $qReader = "'" + $script:readerPath.Replace("'", "''") + "'"
    $qRoot = "'" + $script:caseRoot.Replace("'", "''") + "'"
    $parameters = @("-RepoRoot $qRoot") + $Arguments
    $command = "$warnings = @(); `$items = @(& $qReader $($parameters -join ' ') -WarningVariable warnings); `$payload = ConvertTo-Json -InputObject `$items -Depth 6 -Compress; Write-Output ('__RESULT__' + `$payload); foreach (`$warning in `$warnings) { Write-Output ('__WARNING__' + `$warning) }"
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
    $output = & pwsh -NoLogo -NoProfile -NonInteractive -EncodedCommand $encoded 2>&1
    if ($LASTEXITCODE -ne 0) { throw "memory-read.ps1 falhou: $($output -join "`n")" }
    $lines = @($output | ForEach-Object { [string]$_ })
    $resultLine = @($lines | Where-Object { $_.StartsWith('__RESULT__') }) | Select-Object -Last 1
    if (-not $resultLine) { throw "Leitor não retornou resultado JSON: $($lines -join "`n")" }
    $json = $resultLine.Substring('__RESULT__'.Length)
    $items = @()
    if ($json -and $json -ne 'null') { $items = @($json | ConvertFrom-Json) }
    [pscustomobject]@{ Items = $items; Warnings = @($lines | Where-Object { $_.StartsWith('__WARNING__') }) }
}

try {
    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

    Test-Case 'gravação válida cria front-matter, tags, related e corpo' {
        New-TestRoot
        Invoke-Writer -Tags @('smoke', 'regressao') -Related @('id-relacionado')
        $id = '2026-01-02__teste-basico__001'
        $path = Join-Path $script:caseRoot "memory/entries/$id.md"
        Assert-True (Test-Path -LiteralPath $path -PathType Leaf) 'arquivo de memória não foi criado'
        $raw = Get-Content -LiteralPath $path -Raw
        Assert-True ($raw -match "(?m)^id: $([regex]::Escape($id))\r?$") 'front-matter sem ID esperado'
        Assert-True ($raw.Contains('origin_agent: codex')) 'front-matter sem agente esperado'
        Assert-True ($raw.Contains('tags: [smoke, regressao]')) 'front-matter sem as duas tags'
        Assert-True ($raw.Contains('related: [id-relacionado]')) 'front-matter sem related esperado'
        Assert-True ($raw.Contains('Corpo de teste.')) 'arquivo sem corpo Markdown esperado'
    }

    Test-Case 'gravação registra auditoria' {
        New-TestRoot
        Invoke-Writer
        $auditPath = Join-Path $script:caseRoot 'memory/audit.log'
        $audit = @(Get-Content -LiteralPath $auditPath | ForEach-Object { $_ | ConvertFrom-Json })
        Assert-Equal $audit.Count 1 'quantidade de linhas de auditoria incorreta'
        Assert-Equal $audit[0].action 'write' 'ação de auditoria incorreta'
        Assert-Equal $audit[0].entry_id '2026-01-02__teste-basico__001' 'ID na auditoria incorreto'
    }

    Test-Case 'sequencial incrementa para o mesmo tópico' {
        New-TestRoot
        Invoke-Writer
        Invoke-Writer -Content 'Segundo corpo.' -Timestamp '2026-01-02T11:30:00-03:00'
        Assert-True (Test-Path -LiteralPath (Join-Path $script:caseRoot 'memory/entries/2026-01-02__teste-basico__002.md')) 'sequência não avançou para 002'
    }

    Test-Case 'sequencial reinicia para tópicos diferentes no mesmo dia' {
        New-TestRoot
        Invoke-Writer -Topic 'topico-um'
        Invoke-Writer -Topic 'topico-dois'
        Assert-True (Test-Path -LiteralPath (Join-Path $script:caseRoot 'memory/entries/2026-01-02__topico-um__001.md')) 'primeiro tópico não começou em 001'
        Assert-True (Test-Path -LiteralPath (Join-Path $script:caseRoot 'memory/entries/2026-01-02__topico-dois__001.md')) 'segundo tópico não começou em 001'
    }

    Test-Case '-OriginAgent inválido falha sem criar arquivo' {
        New-TestRoot
        $result = Invoke-InvalidWriter -OriginAgent 'agente-invalido'
        Assert-True ($result.ExitCode -ne 0) 'writer deveria retornar erro'
        Assert-True ($result.Output -match 'OriginAgent inválido') 'saída não informou OriginAgent inválido'
        Assert-Equal @(Get-ChildItem -LiteralPath (Join-Path $script:caseRoot 'memory/entries') -File -Filter '*.md').Count 0 'foi criado arquivo apesar do agente inválido'
    }

    Test-Case '-Topic inválido falha sem criar arquivo' {
        New-TestRoot
        $result = Invoke-InvalidWriter -Topic 'Topic_Invalido'
        Assert-True ($result.ExitCode -ne 0) 'writer deveria retornar erro'
        Assert-True ($result.Output -match 'Topic inválido') 'saída não informou Topic inválido'
        Assert-Equal @(Get-ChildItem -LiteralPath (Join-Path $script:caseRoot 'memory/entries') -File -Filter '*.md').Count 0 'foi criado arquivo apesar do tópico inválido'
    }

    Test-Case 'leitura padrão e filtros por tópico, tag, ID, agente e Since' {
        New-TestRoot
        Invoke-Writer -Tags @('smoke', 'regressao')
        Invoke-Writer -Content 'Segundo corpo.' -Timestamp '2026-01-02T11:30:00-03:00'
        Assert-Equal (Invoke-Reader).Items.Count 2 'leitura padrão não retornou os dois ativos'
        Assert-Equal (Invoke-Reader @('-Topic teste-basico')).Items.Count 2 'filtro de tópico falhou'
        Assert-Equal (Invoke-Reader @('-Topic teste')).Items.Count 0 'tópico parcial correspondeu indevidamente'
        Assert-Equal (Invoke-Reader @('-Tag smoke')).Items.Count 1 'filtro de tag falhou'
        Assert-Equal (Invoke-Reader @('-Id 2026-01-02__teste-basico__001')).Items.Count 1 'filtro por ID falhou'
        Assert-Equal (Invoke-Reader @('-OriginAgent codex')).Items.Count 2 'filtro por agente falhou'
        Assert-Equal (Invoke-Reader @('-Since 2026-01-02T11:00:00-03:00')).Items.Count 1 'filtro Since falhou'
    }

    Test-Case 'IncludeBody inclui corpo somente quando solicitado e leitura não audita' {
        New-TestRoot
        Invoke-Writer -Tags @('smoke', 'regressao')
        $id = '2026-01-02__teste-basico__001'
        $withBody = Invoke-Reader @('-Id', $id, '-IncludeBody')
        Assert-Equal $withBody.Items[0].Body 'Corpo de teste.' 'IncludeBody não expôs o corpo'
        $withoutBody = Invoke-Reader @('-Id', $id)
        Assert-True ($null -eq $withoutBody.Items[0].PSObject.Properties['Body']) 'Body deveria ser omitido sem IncludeBody'
        Assert-Equal (Get-Content -LiteralPath (Join-Path $script:caseRoot 'memory/audit.log')).Count 1 'leitura alterou a auditoria'
    }

    Test-Case 'status active, archived e all' {
        New-TestRoot
        Invoke-Writer
        $archiveFile = Join-Path $script:caseRoot 'memory/entries/archive/2026-01-01__arquivado__001.md'
        @('---', 'id: 2026-01-01__arquivado__001', 'origin_agent: humano', 'timestamp: 2026-01-01T09:00:00-03:00', 'topic: arquivado', 'tags: []', 'status: archived', 'related: []', '---', 'Registro arquivado.') |
            Set-Content -LiteralPath $archiveFile -Encoding utf8
        Assert-Equal (Invoke-Reader @('-Status active')).Items.Count 1 'status active incorreto'
        Assert-Equal (Invoke-Reader @('-Status archived')).Items.Count 1 'status archived incorreto'
        Assert-Equal (Invoke-Reader @('-Status all')).Items.Count 2 'status all incorreto'
    }

    Test-Case 'leitura avisa e ignora arquivo sem front-matter válido' {
        New-TestRoot
        Invoke-Writer
        Set-Content -LiteralPath (Join-Path $script:caseRoot 'memory/entries/malformado.md') -Value @('Isto não tem front-matter YAML.', 'Linha adicional.') -Encoding utf8
        $result = Invoke-Reader
        Assert-Equal $result.Items.Count 1 'registro válido deixou de aparecer ou arquivo inválido foi aceito'
        Assert-True ($result.Warnings.Count -ge 1) 'leitor não emitiu Write-Warning para arquivo inválido'
    }

    # Nao ha teste de "nao sobrescrever arquivo existente": forcar essa colisao
    # via parametros publicos do script (-Date/-Topic) so produz o proximo
    # sequencial (001, 002, ...), nunca uma colisao real. Forcar de outro jeito
    # exigiria pre-criar manualmente o arquivo de destino calculado, por fora
    # da API publica do script -- fora do escopo deste runner.

    Write-Output "$script:passed passou, $script:failed falhou de $($script:passed + $script:failed) testes totais"
    if ($script:failed -gt 0) { exit 1 }
    exit 0
}
finally {
    if (Test-Path -LiteralPath $tempRoot) { Remove-Item -LiteralPath $tempRoot -Recurse -Force }
}
