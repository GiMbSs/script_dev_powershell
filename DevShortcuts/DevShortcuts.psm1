#Requires -Version 5.1
<#
.SYNOPSIS
    DevShortcuts - Atalhos para tarefas cotidianas no Windows
.DESCRIPTION
    Colecao de atalhos para Git, Docker, .env, Dev, Sistema, Web, Data, ML e mais.
    Use 'devhelp' para ver todos os grupos.
.NOTES
    Versao: 2.3.0
    Autor: DevShortcuts
#>

$Script:Version = '2.3.0'

# ============================================================
#  FUNCOES AUXILIARES
# ============================================================

function Enable-Venv {
    param([string]$Path)
    if ($Path -and (Test-Path -LiteralPath $Path -PathType Container) -and (Test-Path -LiteralPath (Join-Path $Path 'Scripts\Activate.ps1') -PathType Leaf)) {
        Write-Host "Ativando venv ($Path)..." -ForegroundColor Green
        . (Join-Path $Path 'Scripts\Activate.ps1')
        return $true
    }
    foreach ($v in @('.venv', 'venv', 'env')) {
        if ((Test-Path -LiteralPath $v -PathType Container) -and (Test-Path -LiteralPath (Join-Path $v 'Scripts\Activate.ps1') -PathType Leaf)) {
            Write-Host "Ativando $v..." -ForegroundColor Green
            . (Join-Path $v 'Scripts\Activate.ps1')
            return $true
        }
    }
    return $false
}

function Test-GitRepo {
    $gitDir = git rev-parse --git-dir 2>$null
    return ($null -ne $gitDir)
}

function Get-CurrentBranch {
    if (Test-GitRepo) {
        $b = git branch --show-current 2>$null
        if (-not $b) {
            $b = git rev-parse --short HEAD 2>$null
        }
        return $b
    }
    return $null
}

function Get-RemoteUrl {
    param([string]$Remote = 'origin')
    if (Test-GitRepo) {
        return git remote get-url $Remote 2>$null
    }
    return $null
}

function Get-EnvVar {
    param([string]$VarName, [string]$FilePath = ".env")
    if (Test-Path $FilePath) {
        $envContent = Get-Content $FilePath -ErrorAction SilentlyContinue
        foreach ($line in $envContent) {
            $trimmed = $line.Trim()
            if ($trimmed.StartsWith("#")) { continue }
            if ($trimmed -match "^\s*$VarName\s*=\s*(.*)$") {
                $val = $matches[1].Trim()
                if ($val -match '^["''](.*)["'']$') {
                    return $matches[1]
                }
                return $val
            }
        }
    }
    return $null
}

function Get-ProjectType {
    if (Test-Path "manage.py") { return "django" }
    if (Test-Path "requirements.txt") { return "python" }
    if (Test-Path "pyproject.toml") { return "python" }
    if (Test-Path "package.json") { return "node" }
    if (Test-Path "pom.xml") { return "java" }
    if (Test-Path "go.mod") { return "go" }
    return "unknown"
}

function Get-VenvPath {
    foreach ($v in @('.venv', 'venv', 'env')) {
        $pythonExe = Join-Path $v 'Scripts\python.exe'
        $activateScript = Join-Path $v 'Scripts\Activate.ps1'
        if ((Test-Path -LiteralPath $v -PathType Container) -and
            (Test-Path -LiteralPath $pythonExe -PathType Leaf) -and
            (Test-Path -LiteralPath $activateScript -PathType Leaf)) {
            return $v
        }
    }
    return $null
}

function Get-PythonVersion {
    $venvPath = Get-VenvPath
    if ($venvPath) {
        $pythonExe = Join-Path $venvPath "Scripts\python.exe"
        if (Test-Path $pythonExe) {
            $version = & $pythonExe --version 2>&1
            if ($version -match "Python (\d+\.\d+)") {
                return $matches[1]
            }
        }
    }
    $python = Get-Command python -ErrorAction SilentlyContinue
    if ($python) {
        $version = python --version 2>&1
        if ($version -match "Python (\d+\.\d+)") {
            return $matches[1]
        }
    }
    return "3.11"
}

function Invoke-DevExternal {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$Command,
        [object[]]$Arguments = @()
    )

    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Comando '$Command' falhou com codigo de saida $LASTEXITCODE."
    }
}

function Test-DevCommand {
    param(
        [Parameter(Mandatory)] [string]$Name,
        [object[]]$VersionArguments = @('--version'),
        [string]$DisplayName = $Name
    )

    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        return [pscustomobject]@{
            Name = $DisplayName
            Status = 'WARN'
            Detail = 'Nao encontrado no PATH'
        }
    }

    try {
        $output = @(& $Name @VersionArguments 2>&1)
        if ($LASTEXITCODE -ne 0) {
            return [pscustomobject]@{
                Name = $DisplayName
                Status = 'WARN'
                Detail = "Disponivel, mas a verificacao retornou codigo $LASTEXITCODE"
            }
        }
        $detail = (($output | Select-Object -First 1) -as [string]).Trim()
        if (-not $detail) { $detail = 'Disponivel' }
        return [pscustomobject]@{ Name = $DisplayName; Status = 'OK'; Detail = $detail }
    } catch {
        return [pscustomobject]@{ Name = $DisplayName; Status = 'WARN'; Detail = $_.Exception.Message }
    }
}

function Test-CurrentDirectoryWritable {
    $probePath = Join-Path (Get-Location) ('.devshortcuts-write-' + [guid]::NewGuid().ToString('N') + '.tmp')
    try {
        [IO.File]::WriteAllText($probePath, '')
        return $true
    } catch {
        return $false
    } finally {
        if (Test-Path -LiteralPath $probePath -PathType Leaf) {
            Remove-Item -LiteralPath $probePath -Force -ErrorAction SilentlyContinue
        }
    }
}

function Get-DevPathDiagnostic {
    $entries = @($env:PATH -split [regex]::Escape([IO.Path]::PathSeparator) | Where-Object { $_ })
    $missing = @($entries | Where-Object { -not (Test-Path -LiteralPath $_ -PathType Container) })
    $duplicates = @($entries | Group-Object { $_.TrimEnd('\', '/').ToLowerInvariant() } | Where-Object Count -gt 1)
    $status = if ($missing.Count -or $duplicates.Count) { 'WARN' } else { 'OK' }
    $detail = "{0} entradas; {1} inexistentes; {2} duplicadas" -f $entries.Count, $missing.Count, $duplicates.Count
    return [pscustomobject]@{ Name = 'PATH'; Status = $status; Detail = $detail }
}

function Get-DevVenvDiagnostic {
    if ($env:VIRTUAL_ENV) {
        $exists = Test-Path -LiteralPath $env:VIRTUAL_ENV -PathType Container
        $status = if ($exists) { 'OK' } else { 'WARN' }
        $detail = if ($exists) { "Ativo: $env:VIRTUAL_ENV" } else { "VIRTUAL_ENV aponta para caminho inexistente: $env:VIRTUAL_ENV" }
        return [pscustomobject]@{ Name = 'Virtualenv'; Status = $status; Detail = $detail }
    }

    $venvPath = Get-VenvPath
    if ($venvPath) {
        return [pscustomobject]@{ Name = 'Virtualenv'; Status = 'WARN'; Detail = "Encontrado em $venvPath, mas nao esta ativo" }
    }
    return [pscustomobject]@{ Name = 'Virtualenv'; Status = 'WARN'; Detail = 'Nenhum ambiente virtual detectado' }
}

function Get-NodeProjectInfo {
    if (-not (Test-Path -LiteralPath 'package.json' -PathType Leaf)) {
        return $null
    }
    try {
        $package = Get-Content -LiteralPath 'package.json' -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    } catch {
        throw "package.json invalido: $($_.Exception.Message)"
    }

    $manager = $null
    if (Test-Path -LiteralPath 'pnpm-lock.yaml' -PathType Leaf) {
        $manager = 'pnpm'
    } elseif (Test-Path -LiteralPath 'yarn.lock' -PathType Leaf) {
        $manager = 'yarn'
    } elseif (Test-Path -LiteralPath 'package-lock.json' -PathType Leaf) {
        $manager = 'npm'
    } elseif ($package.packageManager -match '^(pnpm|yarn|npm)@') {
        $manager = $Matches[1]
    } else {
        $manager = 'npm'
    }

    if (-not (Get-Command $manager -ErrorAction SilentlyContinue)) {
        throw "O projeto requer '$manager', mas o executavel nao foi encontrado no PATH."
    }
    return [pscustomobject]@{ Package = $package; Manager = $manager }
}

function Get-PythonProjectRunner {
    $command = 'python'
    $prefix = @()

    if (Test-Path -LiteralPath 'uv.lock' -PathType Leaf) {
        $command = 'uv'
        $prefix = @('run', 'python')
    } elseif (Test-Path -LiteralPath 'poetry.lock' -PathType Leaf) {
        $command = 'poetry'
        $prefix = @('run', 'python')
    } elseif ((Test-Path -LiteralPath 'Pipfile.lock' -PathType Leaf) -or (Test-Path -LiteralPath 'Pipfile' -PathType Leaf)) {
        $command = 'pipenv'
        $prefix = @('run', 'python')
    } elseif ($env:VIRTUAL_ENV) {
        $activePython = Join-Path $env:VIRTUAL_ENV 'Scripts\python.exe'
        if (Test-Path -LiteralPath $activePython -PathType Leaf) { $command = $activePython }
    } else {
        $venvPath = Get-VenvPath
        if ($venvPath) { $command = Join-Path $venvPath 'Scripts\python.exe' }
    }

    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) {
        throw "O projeto requer '$command', mas o executavel nao foi encontrado."
    }
    return [pscustomobject]@{ Command = $command; Prefix = @($prefix) }
}

function Invoke-NodeProjectScript {
    param(
        [Parameter(Mandatory)] [pscustomobject]$ProjectInfo,
        [Parameter(Mandatory)] [string]$ScriptName,
        [string[]]$Arguments = @()
    )

    $scriptNames = @()
    if ($ProjectInfo.Package.scripts) { $scriptNames = @($ProjectInfo.Package.scripts.PSObject.Properties.Name) }
    if ($scriptNames -notcontains $ScriptName) {
        throw "O script '$ScriptName' nao existe em package.json."
    }
    $commandArguments = @('run', $ScriptName) + @($Arguments)
    Write-Host "Executando: $($ProjectInfo.Manager) run $ScriptName" -ForegroundColor Cyan
    Invoke-DevExternal -Command $ProjectInfo.Manager -Arguments $commandArguments
}

function Invoke-PythonProjectCommand {
    param([Parameter(Mandatory)] [string[]]$Arguments)
    $runner = Get-PythonProjectRunner
    $commandArguments = @($runner.Prefix) + @($Arguments)
    Write-Host "Executando: $($runner.Command) $($commandArguments -join ' ')" -ForegroundColor Cyan
    Invoke-DevExternal -Command $runner.Command -Arguments $commandArguments
}

function Test-PythonProject {
    return (
        (Test-Path -LiteralPath 'manage.py' -PathType Leaf) -or
        (Test-Path -LiteralPath 'pyproject.toml' -PathType Leaf) -or
        (Test-Path -LiteralPath 'requirements.txt' -PathType Leaf) -or
        (Test-Path -LiteralPath 'Pipfile' -PathType Leaf) -or
        (Test-Path -LiteralPath 'main.py' -PathType Leaf) -or
        (Test-Path -LiteralPath 'app.py' -PathType Leaf) -or
        (Test-Path -LiteralPath 'src\main.py' -PathType Leaf)
    )
}

function Invoke-ProjectAction {
    param(
        [Parameter(Mandatory)] [ValidateSet('run', 'test', 'lint', 'format')] [string]$Action,
        [string[]]$Arguments = @()
    )

    if (Test-Path -LiteralPath 'package.json' -PathType Leaf) {
        $nodeProject = Get-NodeProjectInfo
        if ($Action -eq 'run') {
            $scripts = @()
            if ($nodeProject.Package.scripts) { $scripts = @($nodeProject.Package.scripts.PSObject.Properties.Name) }
            if ($scripts -contains 'dev') {
                Invoke-NodeProjectScript -ProjectInfo $nodeProject -ScriptName 'dev' -Arguments $Arguments
            } elseif ($scripts -contains 'start') {
                Invoke-NodeProjectScript -ProjectInfo $nodeProject -ScriptName 'start' -Arguments $Arguments
            } else {
                throw "Nenhum script 'dev' ou 'start' existe em package.json."
            }
        } else {
            Invoke-NodeProjectScript -ProjectInfo $nodeProject -ScriptName $Action -Arguments $Arguments
        }
        return
    }

    if (-not (Test-PythonProject)) {
        throw 'Tipo de projeto nao reconhecido. Esperado package.json ou um projeto Python.'
    }

    switch ($Action) {
        'run' {
            if (Test-Path -LiteralPath 'manage.py' -PathType Leaf) {
                Invoke-PythonProjectCommand -Arguments (@('manage.py', 'runserver') + @($Arguments))
            } elseif (Test-Path -LiteralPath 'main.py' -PathType Leaf) {
                Invoke-PythonProjectCommand -Arguments (@('main.py') + @($Arguments))
            } elseif (Test-Path -LiteralPath 'app.py' -PathType Leaf) {
                Invoke-PythonProjectCommand -Arguments (@('app.py') + @($Arguments))
            } elseif (Test-Path -LiteralPath 'src\main.py' -PathType Leaf) {
                Invoke-PythonProjectCommand -Arguments (@('src\main.py') + @($Arguments))
            } else {
                throw 'Nenhum ponto de entrada Python reconhecido (manage.py, main.py, app.py ou src/main.py).'
            }
        }
        'test' { Invoke-PythonProjectCommand -Arguments (@('-m', 'pytest') + @($Arguments)) }
        'lint' { Invoke-PythonProjectCommand -Arguments (@('-m', 'ruff', 'check', '.') + @($Arguments)) }
        'format' { Invoke-PythonProjectCommand -Arguments (@('-m', 'ruff', 'format', '.') + @($Arguments)) }
    }
}

function Get-EnvFileData {
    param([Parameter(Mandatory)] [string]$Path)

    $keys = [System.Collections.Generic.List[string]]::new()
    $placeholderKeys = [System.Collections.Generic.List[string]]::new()
    foreach ($line in (Get-Content -LiteralPath $Path -ErrorAction Stop)) {
        if ($line -notmatch '^\s*(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') { continue }
        $key = $Matches[1]
        $value = $Matches[2].Trim()
        if ($value -match '^(["''])(.*)\1$') { $value = $Matches[2].Trim() }
        $keys.Add($key)
        if (
            -not $value -or
            $value -match '(?i)^(change[-_ ]?me|replace[-_ ]?me|todo|tbd|xxx+|example|sample|senha[_-]?secreta|your[-_].*|sua[-_].*)$'
        ) {
            $placeholderKeys.Add($key)
        }
    }

    $duplicates = @($keys | Group-Object | Where-Object Count -gt 1 | Select-Object -ExpandProperty Name)
    return [pscustomobject]@{
        Keys = @($keys | Sort-Object -Unique)
        PlaceholderKeys = @($placeholderKeys | Sort-Object -Unique)
        DuplicateKeys = @($duplicates | Sort-Object -Unique)
    }
}

function Test-GitTrackedFile {
    param([Parameter(Mandatory)] [string]$Path)
    if (-not (Get-Command git -ErrorAction SilentlyContinue) -or -not (Test-GitRepo)) { return $false }
    $tracked = @(git ls-files -- $Path 2>$null)
    return ($LASTEXITCODE -eq 0 -and $tracked.Count -gt 0)
}

function Test-GitIgnoredFile {
    param([Parameter(Mandatory)] [string]$Path)
    if (-not (Get-Command git -ErrorAction SilentlyContinue) -or -not (Test-GitRepo)) { return $false }
    git check-ignore --quiet --no-index -- $Path 2>$null
    return ($LASTEXITCODE -eq 0)
}

function Get-TrackedRiskFiles {
    if (-not (Get-Command git -ErrorAction SilentlyContinue) -or -not (Test-GitRepo)) { return @() }
    $trackedFiles = @(git ls-files 2>$null)
    if ($LASTEXITCODE -ne 0) { return @() }

    return @($trackedFiles | Where-Object {
            $fileName = [IO.Path]::GetFileName($_).ToLowerInvariant()
            $safeEnvTemplate = $fileName -in @('.env.example', '.env.sample', '.env.template')
            ((($fileName -eq '.env') -or $fileName.StartsWith('.env.')) -and -not $safeEnvTemplate) -or
            $fileName -match '\.(pem|key|pfx|p12)$' -or
            $fileName -match '(credential|credentials|secret|secrets)'
        } | Sort-Object -Unique)
}

# ============================================================
#  AJUDA
# ============================================================

function Show-DevHelp {
    param([string]$Group)

    if ($Group) {
        switch ($Group.ToLower()) {
            'git' { Show-GitHelp }
            'docker' { Show-DockerHelp }
            'env' { Show-EnvHelp }
            'dev' { Show-DevHelpGroup }
            'sys' { Show-SysHelp }
            'web' { Show-WebHelp }
            'data' { Show-DataHelp }
            'auto' { Show-AutoHelp }
            'ml' { Show-MLHelp }
            'ops' { Show-OpsHelp }
            'study' { Show-StudyHelp }
            'tools' { Show-ToolsHelp }
            'gcom' { Show-GcomHelp }
            'gco' { Show-GcoHelp }
            'gpush' { Show-GpushHelp }
            'gnew' { Show-GnewHelp }
            'ginit' { Show-GinitHelp }
            'dinit' { Show-DinitHelp }
            'dexec' { Show-DexecHelp }
            'port' { Show-PortHelp }
            'mkproj' { Show-MkprojHelp }
            'env-new' { Show-EnvNewHelp }
            'env-show' { Show-EnvShowHelp }
            'env-check' { Show-EnvCheckHelp }
            'dj-start' { Show-DjStartHelp }
            'dj-app' { Show-DjAppHelp }
            'flask-new' { Show-FlaskNewHelp }
            'fastapi-new' { Show-FastapiNewHelp }
            'ml-env' { Show-MlEnvHelp }
            'ml-notebook' { Show-MlNotebookHelp }
            'py-lint' { Show-PyLintHelp }
            'api-test' { Show-ApiTestHelp }
            'nb-new' { Show-NbNewHelp }
            'csv-view' { Show-CsvViewHelp }
            'script-new' { Show-ScriptNewHelp }
            'study-new' { Show-StudyNewHelp }
            'py-encode' { Show-PyEncodeHelp }
            'py-hash' { Show-PyHashHelp }
            'py-json' { Show-PyJsonHelp }
            'py-calc' { Show-PyCalcHelp }
            'deploy-check' { Show-DeployCheckHelp }
            'serve' { Show-ServeHelp }
            'deps' { Show-DepsHelp }
            'dev-doctor' { Show-DevDoctorHelp }
            'dev-run' { Show-DevActionHelp -CommandName 'dev-run' -Description 'Executa o projeto detectado' }
            'dev-test' { Show-DevActionHelp -CommandName 'dev-test' -Description 'Executa os testes do projeto' }
            'dev-lint' { Show-DevActionHelp -CommandName 'dev-lint' -Description 'Executa o lint do projeto' }
            'dev-format' { Show-DevActionHelp -CommandName 'dev-format' -Description 'Formata o projeto' }
            default {
                Write-Host ''
                Write-Host ('  [' + $Group + '] nao encontrado') -ForegroundColor Red
                Write-Host ''
                Write-Host '  Grupos disponiveis:' -ForegroundColor Yellow
                Write-Host '    git, docker, env, dev, sys, web, data, auto, ml, ops, study, tools' -ForegroundColor White
                Write-Host ''
                Write-Host '  Uso: ' -NoNewline -ForegroundColor Cyan
                Write-Host 'devhelp <grupo ou comando>' -ForegroundColor Green
                Write-Host '  Ex: ' -NoNewline -ForegroundColor DarkGray
                Write-Host 'devhelp git' -ForegroundColor White -NoNewline
                Write-Host ' ou ' -NoNewline -ForegroundColor DarkGray
                Write-Host 'devhelp port' -ForegroundColor White
                Write-Host ''
            }
        }
        return
    }

    Write-Host ''
    Write-Host ('  DevShortcuts v' + $Script:Version + ' - Atalhos para o dia a dia no Windows') -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 56)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Grupo        Atalhos   Descricao' -ForegroundColor White
    Write-Host '  -----        -------   ---------' -ForegroundColor DarkGray
    Write-Host '  ' -NoNewline; Write-Host 'git          11        ' -ForegroundColor Green -NoNewline; Write-Host 'Comandos Git inteligentes [status, commit, push...]'
    Write-Host '  ' -NoNewline; Write-Host 'docker       10        ' -ForegroundColor Green -NoNewline; Write-Host 'Gerenciar containers, compose e templates'
    Write-Host '  ' -NoNewline; Write-Host 'env          5         ' -ForegroundColor Green -NoNewline; Write-Host 'Arquivos .env, consistencia e protecao de segredos'
    Write-Host '  ' -NoNewline; Write-Host 'dev          10        ' -ForegroundColor Green -NoNewline; Write-Host 'Projeto, dependencias, qualidade e diagnostico'
    Write-Host '  ' -NoNewline; Write-Host 'sys          5         ' -ForegroundColor Green -NoNewline; Write-Host 'Utilidades do sistema [IP, DNS, CPU, PATH]'
    Write-Host '  ' -NoNewline; Write-Host 'web          5         ' -ForegroundColor Green -NoNewline; Write-Host 'Django, Flask, FastAPI e testes HTTP'
    Write-Host '  ' -NoNewline; Write-Host 'data         4         ' -ForegroundColor Green -NoNewline; Write-Host 'Jupyter, CSV nativo/pandas, inspecao de dados'
    Write-Host '  ' -NoNewline; Write-Host 'auto         3         ' -ForegroundColor Green -NoNewline; Write-Host 'Scripts CLI, linting moderno (Ruff/Flake8)'
    Write-Host '  ' -NoNewline; Write-Host 'ml           2         ' -ForegroundColor Green -NoNewline; Write-Host 'Ambientes modulares de Machine Learning e notebooks'
    Write-Host '  ' -NoNewline; Write-Host 'ops          4         ' -ForegroundColor Green -NoNewline; Write-Host 'Deploy check seguro, requirements, git init'
    Write-Host '  ' -NoNewline; Write-Host 'study        4         ' -ForegroundColor Green -NoNewline; Write-Host 'Estrutura de estudos e inspecao Python'
    Write-Host '  ' -NoNewline; Write-Host 'tools        4         ' -ForegroundColor Green -NoNewline; Write-Host 'JSON, hash, encode e calculadora nativos/ultrarrápidos'
    Write-Host ''
    Write-Host '  Dica: Todos os comandos aceitam parametros CLI ou modo interativo!' -ForegroundColor Yellow
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'devhelp <grupo>' -ForegroundColor Yellow -NoNewline
    Write-Host '    Ex: devhelp web'
    Write-Host '       ' -NoNewline -ForegroundColor White
    Write-Host 'devhelp <comando>' -ForegroundColor Yellow -NoNewline
    Write-Host ' Ex: devhelp port'
    Write-Host ''
}

function Show-GitHelp {
    Write-Host ''
    Write-Host '  Git - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'gs [args]             ' -ForegroundColor Green -NoNewline; Write-Host 'git status'
    Write-Host '  ' -NoNewline; Write-Host 'ga [arquivos]         ' -ForegroundColor Green -NoNewline; Write-Host 'git add (padrao: .)'
    Write-Host '  ' -NoNewline; Write-Host 'gcom [msg]            ' -ForegroundColor Green -NoNewline; Write-Host 'git commit [direto ou prompt convencional]'
    Write-Host '  ' -NoNewline; Write-Host 'gpush [remote] [b]    ' -ForegroundColor Green -NoNewline; Write-Host 'git push [auto-detecta remote/branch/upstream]'
    Write-Host '  ' -NoNewline; Write-Host 'gpull [remote] [b]    ' -ForegroundColor Green -NoNewline; Write-Host 'git pull [auto-detecta remote/branch/upstream]'
    Write-Host '  ' -NoNewline; Write-Host 'glog [qtd]            ' -ForegroundColor Green -NoNewline; Write-Host 'git log --oneline --graph (padrao: 20)'
    Write-Host '  ' -NoNewline; Write-Host 'gb [pattern]          ' -ForegroundColor Green -NoNewline; Write-Host 'git branch'
    Write-Host '  ' -NoNewline; Write-Host 'gco [branch]          ' -ForegroundColor Green -NoNewline; Write-Host 'git checkout [direto ou menu numerado]'
    Write-Host '  ' -NoNewline; Write-Host 'gdiff [args]          ' -ForegroundColor Green -NoNewline; Write-Host 'git diff'
    Write-Host '  ' -NoNewline; Write-Host 'gnew [nome] [base]    ' -ForegroundColor Green -NoNewline; Write-Host 'Cria nova branch'
    Write-Host '  ' -NoNewline; Write-Host 'ginit [nome] [branch] ' -ForegroundColor Green -NoNewline; Write-Host 'Inicializa repo com protecao de .gitignore'
    Write-Host ''
}

function Show-DockerHelp {
    Write-Host ''
    Write-Host '  Docker - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'dps                   ' -ForegroundColor Green -NoNewline; Write-Host 'docker ps [containers ativos]'
    Write-Host '  ' -NoNewline; Write-Host 'dpsa                  ' -ForegroundColor Green -NoNewline; Write-Host 'docker ps -a [todos os containers]'
    Write-Host '  ' -NoNewline; Write-Host 'dimg                  ' -ForegroundColor Green -NoNewline; Write-Host 'docker images'
    Write-Host '  ' -NoNewline; Write-Host 'dup [args]            ' -ForegroundColor Green -NoNewline; Write-Host 'docker compose up -d'
    Write-Host '  ' -NoNewline; Write-Host 'ddown [args]          ' -ForegroundColor Green -NoNewline; Write-Host 'docker compose down'
    Write-Host '  ' -NoNewline; Write-Host 'drestart [svc]        ' -ForegroundColor Green -NoNewline; Write-Host 'docker compose restart'
    Write-Host '  ' -NoNewline; Write-Host 'dlogs [svc]           ' -ForegroundColor Green -NoNewline; Write-Host 'docker compose logs -f'
    Write-Host '  ' -NoNewline; Write-Host 'dexec [cont] [cmd]    ' -ForegroundColor Green -NoNewline; Write-Host 'docker exec -it [direto ou menu]'
    Write-Host '  ' -NoNewline; Write-Host 'dclean [-Force]       ' -ForegroundColor Green -NoNewline; Write-Host 'Limpa Docker com confirmacao e suporte a -WhatIf'
    Write-Host '  ' -NoNewline; Write-Host 'dinit                 ' -ForegroundColor Green -NoNewline; Write-Host 'Gera Dockerfile e compose personalizados'
    Write-Host ''
}

function Show-EnvHelp {
    Write-Host ''
    Write-Host '  .env - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'env-new [destino]     ' -ForegroundColor Green -NoNewline; Write-Host 'Cria .env padrao com template'
    Write-Host '  ' -NoNewline; Write-Host 'env-edit [arquivo]    ' -ForegroundColor Green -NoNewline; Write-Host 'Abre .env no editor (Code/Notepad)'
    Write-Host '  ' -NoNewline; Write-Host 'env-show [arquivo]    ' -ForegroundColor Green -NoNewline; Write-Host 'Exibe .env mascarando senhas/chaves'
    Write-Host '  ' -NoNewline; Write-Host 'env-copy [src] [dst]  ' -ForegroundColor Green -NoNewline; Write-Host 'Copia .env.example para .env'
    Write-Host '  ' -NoNewline; Write-Host 'env-check [-Strict]   ' -ForegroundColor Green -NoNewline; Write-Host 'Compara chaves e detecta arquivos sensiveis no Git'
    Write-Host ''
}

function Show-DevHelpGroup {
    Write-Host ''
    Write-Host '  Dev - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'serve [porta]         ' -ForegroundColor Green -NoNewline; Write-Host 'Inicia servidor local [Django, Node, FastAPI, Flask, HTML]'
    Write-Host '  ' -NoNewline; Write-Host 'deps                  ' -ForegroundColor Green -NoNewline; Write-Host 'Instala dependencias [uv, pip, npm, pnpm, yarn, poetry]'
    Write-Host '  ' -NoNewline; Write-Host 'mkproj [nome] [-Docker]' -ForegroundColor Green -NoNewline; Write-Host 'Cria estrutura completa de projeto'
    Write-Host '  ' -NoNewline; Write-Host 'pyvenv [nome]         ' -ForegroundColor Green -NoNewline; Write-Host 'Cria e ativa virtualenv (.venv/venv)'
    Write-Host '  ' -NoNewline; Write-Host 'port [porta] [-Kill]  ' -ForegroundColor Green -NoNewline; Write-Host 'Inspeciona porta (mostra processo e opcao de matar)'
    Write-Host '  ' -NoNewline; Write-Host 'dev-doctor [-PassThru]' -ForegroundColor Green -NoNewline; Write-Host 'Diagnostica ferramentas, PATH, venv e permissoes'
    Write-Host '  ' -NoNewline; Write-Host 'dev-run [args]        ' -ForegroundColor Green -NoNewline; Write-Host 'Executa o projeto com o gerenciador detectado'
    Write-Host '  ' -NoNewline; Write-Host 'dev-test [args]       ' -ForegroundColor Green -NoNewline; Write-Host 'Executa testes Python ou Node.js'
    Write-Host '  ' -NoNewline; Write-Host 'dev-lint [args]       ' -ForegroundColor Green -NoNewline; Write-Host 'Executa lint Python ou Node.js'
    Write-Host '  ' -NoNewline; Write-Host 'dev-format [args]     ' -ForegroundColor Green -NoNewline; Write-Host 'Formata codigo Python ou Node.js'
    Write-Host ''
}

function Show-SysHelp {
    Write-Host ''
    Write-Host '  Sistema - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'myip                  ' -ForegroundColor Green -NoNewline; Write-Host 'Mostra IP local e IP publico'
    Write-Host '  ' -NoNewline; Write-Host 'flush-dns             ' -ForegroundColor Green -NoNewline; Write-Host 'Limpa cache DNS do Windows'
    Write-Host '  ' -NoNewline; Write-Host 'sysinfo               ' -ForegroundColor Green -NoNewline; Write-Host 'Info de CPU, RAM, OS e armazenamento'
    Write-Host '  ' -NoNewline; Write-Host 'recycle [-Force]      ' -ForegroundColor Green -NoNewline; Write-Host 'Esvazia a lixeira com confirmacao e -WhatIf'
    Write-Host '  ' -NoNewline; Write-Host 'path-edit             ' -ForegroundColor Green -NoNewline; Write-Host 'Lista entradas do PATH e abre editor GUI'
    Write-Host ''
}

function Show-WebHelp {
    Write-Host ''
    Write-Host '  Web Dev - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'dj-start [nome]       ' -ForegroundColor Green -NoNewline; Write-Host 'Cria projeto Django completo e organizado'
    Write-Host '  ' -NoNewline; Write-Host 'dj-app [nome]         ' -ForegroundColor Green -NoNewline; Write-Host 'Cria app Django com pasta templates correta'
    Write-Host '  ' -NoNewline; Write-Host 'flask-new [nome]      ' -ForegroundColor Green -NoNewline; Write-Host 'Cria projeto Flask com templates e static'
    Write-Host '  ' -NoNewline; Write-Host 'fastapi-new [nome]    ' -ForegroundColor Green -NoNewline; Write-Host 'Cria projeto FastAPI moderno e modular'
    Write-Host '  ' -NoNewline; Write-Host 'api-test [url] [met]  ' -ForegroundColor Green -NoNewline; Write-Host 'Testa endpoint HTTP com formatacao JSON'
    Write-Host ''
}

function Show-DataHelp {
    Write-Host ''
    Write-Host '  Data Science - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'jup                   ' -ForegroundColor Green -NoNewline; Write-Host 'Inicia Jupyter Notebook/Lab no venv'
    Write-Host '  ' -NoNewline; Write-Host 'nb-new [nome]         ' -ForegroundColor Green -NoNewline; Write-Host 'Cria notebook .ipynb com imports essenciais'
    Write-Host '  ' -NoNewline; Write-Host 'csv-view [csv] [linhas]' -ForegroundColor Green -NoNewline; Write-Host 'Visualiza CSV no terminal (seguro e rapido)'
    Write-Host '  ' -NoNewline; Write-Host 'data-check [csv]      ' -ForegroundColor Green -NoNewline; Write-Host 'Analise rapida de dataset [shape, nulls, tipos]'
    Write-Host ''
}

function Show-AutoHelp {
    Write-Host ''
    Write-Host '  Automacao - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'script-new [nome]     ' -ForegroundColor Green -NoNewline; Write-Host 'Cria script Python CLI com argparse'
    Write-Host '  ' -NoNewline; Write-Host 'py-run [arquivo]      ' -ForegroundColor Green -NoNewline; Write-Host 'Executa script com tratamento de excecoes'
    Write-Host '  ' -NoNewline; Write-Host 'py-lint [caminho]     ' -ForegroundColor Green -NoNewline; Write-Host 'Roda linters modernos (Ruff / Black / Flake8 / Mypy)'
    Write-Host ''
}

function Show-MLHelp {
    Write-Host ''
    Write-Host '  Machine Learning - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'ml-env [preset]       ' -ForegroundColor Green -NoNewline; Write-Host 'Cria ambiente ML sob medida (Data/PyTorch/Full)'
    Write-Host '  ' -NoNewline; Write-Host 'ml-notebook [nome]    ' -ForegroundColor Green -NoNewline; Write-Host 'Cria notebook com template completo de ML'
    Write-Host ''
}

function Show-OpsHelp {
    Write-Host ''
    Write-Host '  DevOps - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'req-gen               ' -ForegroundColor Green -NoNewline; Write-Host 'Gera requirements.txt do ambiente atual'
    Write-Host '  ' -NoNewline; Write-Host 'req-freeze            ' -ForegroundColor Green -NoNewline; Write-Host 'Congela versoes exatas no requirements.txt'
    Write-Host '  ' -NoNewline; Write-Host 'deploy-check          ' -ForegroundColor Green -NoNewline; Write-Host 'Auditoria de deploy (.env, gitignore, uncommitted, debug)'
    Write-Host '  ' -NoNewline; Write-Host 'gh-init [url]         ' -ForegroundColor Green -NoNewline; Write-Host 'Inicializa repo e conecta com GitHub CLI/Origin'
    Write-Host ''
}

function Show-StudyHelp {
    Write-Host ''
    Write-Host '  Estudo - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'study-new [nome]      ' -ForegroundColor Green -NoNewline; Write-Host 'Cria pasta de estudos organizada'
    Write-Host '  ' -NoNewline; Write-Host 'py-version            ' -ForegroundColor Green -NoNewline; Write-Host 'Exibe versoes do Python, Pip e venv ativo'
    Write-Host '  ' -NoNewline; Write-Host 'py-upgrade            ' -ForegroundColor Green -NoNewline; Write-Host 'Atualiza pip, setuptools e wheel'
    Write-Host '  ' -NoNewline; Write-Host 'doc-search [termo]    ' -ForegroundColor Green -NoNewline; Write-Host 'Pesquisa na documentacao Python (pydoc)'
    Write-Host ''
}

function Show-ToolsHelp {
    Write-Host ''
    Write-Host '  Utilitarios - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'py-calc [expressao]   ' -ForegroundColor Green -NoNewline; Write-Host 'Calculadora nativa de expressoes'
    Write-Host '  ' -NoNewline; Write-Host 'py-json [json/arq]    ' -ForegroundColor Green -NoNewline; Write-Host 'Formatador JSON nativo e instantaneo'
    Write-Host '  ' -NoNewline; Write-Host 'py-encode [txt] [opc] ' -ForegroundColor Green -NoNewline; Write-Host 'Codifica/decodifica Base64 e URL nativo'
    Write-Host '  ' -NoNewline; Write-Host 'py-hash [txt/arq]     ' -ForegroundColor Green -NoNewline; Write-Host 'Gera hash SHA256 e MD5 instantaneo'
    Write-Host ''
}

function Show-PortHelp {
    Write-Host ''
    Write-Host '  port - Inspecionar e Gerenciar Portas' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'port [numero_porta] [-Kill]' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Exemplos:' -ForegroundColor Yellow
    Write-Host '    port 8000           ' -ForegroundColor Green -NoNewline; Write-Host '# Mostra PID e processo na porta 8000'
    Write-Host '    port 3000 -Kill     ' -ForegroundColor Green -NoNewline; Write-Host '# Mata imediatamente o processo na porta 3000'
    Write-Host '    port                ' -ForegroundColor Green -NoNewline; Write-Host '# Modo interativo'
    Write-Host ''
}

function Show-GcomHelp {
    Write-Host ''
    Write-Host '  gcom - Git Commit Inteligente' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'gcom [mensagem]' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Exemplos:' -ForegroundColor Yellow
    Write-Host '    gcom "feat: adiciona login"  ' -ForegroundColor Green -NoNewline; Write-Host '# Commit direto'
    Write-Host '    gcom                         ' -ForegroundColor Green -NoNewline; Write-Host '# Mostra arquivos staged e abre prompt'
    Write-Host ''
}

function Show-GcoHelp {
    Write-Host ''
    Write-Host '  gco - Git Checkout Inteligente' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'gco [nome_da_branch]' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Exemplos:' -ForegroundColor Yellow
    Write-Host '    gco main            ' -ForegroundColor Green -NoNewline; Write-Host '# Checkout direto para main'
    Write-Host '    gco                 ' -ForegroundColor Green -NoNewline; Write-Host '# Abre menu numerado de branches'
    Write-Host ''
}

function Show-GpushHelp {
    Write-Host ''
    Write-Host '  gpush - Git Push com Upstream Automatico' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'gpush [remote] [branch]' -ForegroundColor Green
    Write-Host ''
}

function Show-GnewHelp {
    Write-Host ''
    Write-Host '  gnew - Criar Nova Branch' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'gnew [nome_da_branch] [base]' -ForegroundColor Green
    Write-Host ''
}

function Show-GinitHelp {
    Write-Host ''
    Write-Host '  ginit - Inicializar Repositorio Git Seguro' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'ginit [nome_repo] [branch_padrao]' -ForegroundColor Green
    Write-Host ''
}

function Show-DinitHelp {
    Write-Host ''
    Write-Host '  dinit - Gerar Dockerfile e Compose Sob Medida' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'dinit' -ForegroundColor Green
    Write-Host ''
}

function Show-DexecHelp {
    Write-Host ''
    Write-Host '  dexec - Executar Shell em Container' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'dexec [container] [comando]' -ForegroundColor Green
    Write-Host ''
}

function Show-EnvNewHelp {
    Write-Host ''
    Write-Host '  env-new - Criar Arquivo .env' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'env-new [caminho_arquivo]' -ForegroundColor Green
    Write-Host ''
}

function Show-EnvShowHelp {
    Write-Host ''
    Write-Host '  env-show - Exibir .env com Mascaramento Seguro' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'env-show [caminho_arquivo]' -ForegroundColor Green
    Write-Host ''
}

function Show-EnvCheckHelp {
    Write-Host ''
    Write-Host '  env-check - Verificar Consistencia e Seguranca do .env' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 58)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'env-check [-File .env] [-ExampleFile .env.example] [-Strict] [-PassThru]' -ForegroundColor Green
    Write-Host '  Compara apenas nomes de chaves e verifica arquivos sensiveis rastreados.'
    Write-Host '  Nunca exibe valores. -Strict reprova extras, placeholders e duplicatas.' -ForegroundColor DarkGray
    Write-Host ''
}

function Show-MkprojHelp {
    Write-Host ''
    Write-Host '  mkproj - Criar Estrutura Completa de Projeto' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'mkproj [nome_do_projeto] [-WithDocker]' -ForegroundColor Green
    Write-Host ''
}

function Show-DjStartHelp {
    Write-Host ''
    Write-Host '  dj-start - Criar Projeto Django' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'dj-start [nome_do_projeto]' -ForegroundColor Green
    Write-Host ''
}

function Show-DjAppHelp {
    Write-Host ''
    Write-Host '  dj-app - Criar App Django' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'dj-app [nome_do_app]' -ForegroundColor Green
    Write-Host ''
}

function Show-FlaskNewHelp {
    Write-Host ''
    Write-Host '  flask-new - Criar Projeto Flask' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'flask-new [nome_do_projeto]' -ForegroundColor Green
    Write-Host ''
}

function Show-FastapiNewHelp {
    Write-Host ''
    Write-Host '  fastapi-new - Criar Projeto FastAPI Moderno' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'fastapi-new [nome_do_projeto] [-Force]' -ForegroundColor Green
    Write-Host ''
}

function Show-MlEnvHelp {
    Write-Host ''
    Write-Host '  ml-env - Criar Ambiente de Machine Learning' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'ml-env [preset]' -ForegroundColor Green
    Write-Host ''
}

function Show-MlNotebookHelp {
    Write-Host ''
    Write-Host '  ml-notebook - Criar Notebook de Machine Learning' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'ml-notebook [nome_do_notebook] [-Force]' -ForegroundColor Green
    Write-Host ''
}

function Show-PyLintHelp {
    Write-Host ''
    Write-Host '  py-lint - Linting Moderno e Rapido' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'py-lint [caminho]' -ForegroundColor Green
    Write-Host ''
}

function Show-ApiTestHelp {
    Write-Host ''
    Write-Host '  api-test - Testar Endpoint HTTP' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'api-test [url] [metodo] [corpo]' -ForegroundColor Green
    Write-Host ''
}

function Show-NbNewHelp {
    Write-Host ''
    Write-Host '  nb-new - Criar Notebook Jupyter' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'nb-new [nome_notebook] [-Force]' -ForegroundColor Green
    Write-Host ''
}

function Show-CsvViewHelp {
    Write-Host ''
    Write-Host '  csv-view - Visualizar Arquivo CSV' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'csv-view [caminho_csv] [num_linhas]' -ForegroundColor Green
    Write-Host ''
}

function Show-ScriptNewHelp {
    Write-Host ''
    Write-Host '  script-new - Criar Script Python CLI' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'script-new [nome_script] [-Force]' -ForegroundColor Green
    Write-Host ''
}

function Show-StudyNewHelp {
    Write-Host ''
    Write-Host '  study-new - Criar Estrutura de Estudos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'study-new [nome_pasta] [-Force]' -ForegroundColor Green
    Write-Host ''
}

function Show-PyEncodeHelp {
    Write-Host ''
    Write-Host '  py-encode - Codificacao/Decodificacao Base64 e URL' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'py-encode [texto] [1=b64enc|2=b64dec|3=urlenc|4=urldec]' -ForegroundColor Green
    Write-Host ''
}

function Show-PyHashHelp {
    Write-Host ''
    Write-Host '  py-hash - Gerar Hash de Arquivo ou Texto' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'py-hash [caminho_ou_texto] [SHA256|MD5|SHA1]' -ForegroundColor Green
    Write-Host ''
}

function Show-PyJsonHelp {
    Write-Host ''
    Write-Host '  py-json - Formatar e Validar JSON' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'py-json [arquivo_ou_string_json]' -ForegroundColor Green
    Write-Host ''
}

function Show-PyCalcHelp {
    Write-Host ''
    Write-Host '  py-calc - Avaliacao Rapida de Expressoes' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'py-calc [expressao_matematica]' -ForegroundColor Green
    Write-Host ''
}

function Show-DeployCheckHelp {
    Write-Host ''
    Write-Host '  deploy-check - Auditoria Pre-Deploy' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'deploy-check' -ForegroundColor Green
    Write-Host ''
}

function Show-ServeHelp {
    Write-Host ''
    Write-Host '  serve - Iniciar Servidor de Desenvolvimento' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'serve [porta]' -ForegroundColor Green
    Write-Host ''
}

function Show-DepsHelp {
    Write-Host ''
    Write-Host '  deps - Instalador Inteligente de Dependencias' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'deps' -ForegroundColor Green
    Write-Host ''
}

function Show-DevDoctorHelp {
    Write-Host ''
    Write-Host '  dev-doctor - Diagnostico do Ambiente de Desenvolvimento' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 58)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'dev-doctor [-PassThru]' -ForegroundColor Green
    Write-Host '  Verifica PowerShell, Git, Docker, Python, Node, uv, PATH, venv e escrita.'
    Write-Host '  -PassThru retorna um objeto estruturado para automacao.' -ForegroundColor DarkGray
    Write-Host ''
}

function Show-DevActionHelp {
    param([string]$CommandName, [string]$Description)
    Write-Host ''
    Write-Host "  $CommandName - $Description" -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 58)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host "$CommandName [argumentos adicionais]" -ForegroundColor Green
    Write-Host '  Node.js: pnpm/yarn/npm conforme lockfile; usa scripts do package.json.'
    Write-Host '  Python: uv/poetry/pipenv conforme lockfile; fallback para venv/python.'
    Write-Host ''
}

# ============================================================
#  GIT
# ============================================================

function gs {
    param([string[]]$GitArgs)
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        Write-Host 'Use ginit para criar um novo repositorio' -ForegroundColor Yellow
        return
    }
    if ($GitArgs) {
        git status @GitArgs
    } else {
        git status
    }
}

function ga {
    param([string[]]$Files = @('.'))
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    try {
        Invoke-DevExternal -Command 'git' -Arguments (@('add') + $Files)
        Write-Host "Arquivos adicionados ao staging: $($Files -join ' ')" -ForegroundColor Green
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

function gcom {
    param([string]$Message)
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    
    $staged = git diff --cached --name-only 2>$null
    if (-not $staged) {
        Write-Host 'Nenhum arquivo no staging. Use ga primeiro' -ForegroundColor Yellow
        return
    }

    if ($Message) {
        git commit -m $Message
        return
    }
    
    Write-Host ''
    Write-Host '  Arquivos no staging:' -ForegroundColor Cyan
    $staged | ForEach-Object { Write-Host ('    ' + $_) -ForegroundColor White }
    Write-Host ''
    
    Write-Host '  Convencoes de commit:' -ForegroundColor Yellow
    Write-Host '    feat: nova funcionalidade' -ForegroundColor DarkGray
    Write-Host '    fix: correcao de bug' -ForegroundColor DarkGray
    Write-Host '    docs: documentacao' -ForegroundColor DarkGray
    Write-Host '    style: formatacao' -ForegroundColor DarkGray
    Write-Host '    refactor: refatoracao' -ForegroundColor DarkGray
    Write-Host '    test: testes' -ForegroundColor DarkGray
    Write-Host '    chore: manutencao' -ForegroundColor DarkGray
    Write-Host ''
    
    $msg = Read-Host 'Mensagem do commit'
    if ($msg) {
        git commit -m $msg
    } else {
        Write-Host 'Commit cancelado' -ForegroundColor Yellow
    }
}

function gpush {
    param([string]$Remote, [string]$Branch)
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    
    if (-not $Branch) {
        $Branch = Get-CurrentBranch
    }
    $remoteWasExplicit = $PSBoundParameters.ContainsKey('Remote')
    $branchWasExplicit = $PSBoundParameters.ContainsKey('Branch')
    $RemoteName = if ($Remote) { $Remote } else { 'origin' }

    if (-not $Branch) {
        Write-Host 'Nao foi possivel determinar a branch atual (HEAD destacado?)' -ForegroundColor Red
        return
    }
    
    $configuredRemote = Get-RemoteUrl $RemoteName
    if (-not $configuredRemote) {
        Write-Host "Nenhum remote '$RemoteName' configurado" -ForegroundColor Yellow
        $addRemote = Read-Host 'Deseja adicionar um remote? [s/N]'
        if ($addRemote -eq 's' -or $addRemote -eq 'S') {
            $url = Read-Host 'URL do repositorio remoto'
            if ($url) {
                git remote add $RemoteName $url
                $configuredRemote = $url
            } else {
                Write-Host 'Operacao cancelada' -ForegroundColor Yellow
                return
            }
        } else {
            Write-Host 'Push cancelado' -ForegroundColor Yellow
            return
        }
    }
    
    Write-Host "Push para: $configuredRemote" -ForegroundColor Cyan
    Write-Host "Branch: $Branch" -ForegroundColor Cyan
    
    $tracking = git rev-parse --abbrev-ref ('@{upstream}') 2>$null
    if (-not $tracking) {
        Write-Host 'Configurando upstream...' -ForegroundColor Yellow
        git push -u $RemoteName $Branch
    } elseif ($remoteWasExplicit -or $branchWasExplicit) {
        git push $RemoteName $Branch
    } else {
        git push
    }
}

function gpull {
    param([string]$Remote, [string]$Branch)
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    
    if (-not $Branch) {
        $Branch = Get-CurrentBranch
    }
    $remoteWasExplicit = $PSBoundParameters.ContainsKey('Remote')
    $branchWasExplicit = $PSBoundParameters.ContainsKey('Branch')
    $RemoteName = if ($Remote) { $Remote } else { 'origin' }

    if (-not $Branch) {
        Write-Host 'Nao foi possivel determinar a branch atual (HEAD destacado?)' -ForegroundColor Red
        return
    }
    
    $configuredRemote = Get-RemoteUrl $RemoteName
    if (-not $configuredRemote) {
        Write-Host "Nenhum remote '$RemoteName' configurado" -ForegroundColor Yellow
        return
    }
    
    Write-Host "Pull de: $configuredRemote" -ForegroundColor Cyan
    Write-Host "Branch: $Branch" -ForegroundColor Cyan
    
    $tracking = git rev-parse --abbrev-ref ('@{upstream}') 2>$null
    if (-not $tracking -or $remoteWasExplicit -or $branchWasExplicit) {
        git pull $RemoteName $Branch
    } else {
        git pull
    }
}

function glog {
    param([int]$Count = 20, [string[]]$LogArgs)
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    if ($LogArgs) {
        git log --oneline --graph --decorate -$Count @LogArgs
    } else {
        git log --oneline --graph --decorate -$Count
    }
}

function gb {
    param([string]$Pattern)
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    if ($Pattern) {
        git branch --list "*$Pattern*"
    } else {
        git branch -a
    }
}

function gco {
    param([string]$Branch)
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    
    if ($Branch) {
        git checkout $Branch
        return
    }
    
    $branches = git branch --format='%(refname:short)' 2>$null
    if (-not $branches) {
        Write-Host 'Nenhuma branch encontrada' -ForegroundColor Yellow
        return
    }
    
    $current = Get-CurrentBranch
    Write-Host ''
    Write-Host ('  Branch atual: ' + $current) -ForegroundColor Cyan
    Write-Host '  Branches disponiveis:' -ForegroundColor Cyan
    $i = 1
    $branchList = @($branches)
    foreach ($b in $branchList) {
        $cleanB = $b.Trim()
        if ($cleanB -eq $current) {
            Write-Host ('  [' + $i + '] ' + $cleanB + ' *') -ForegroundColor Green
        } else {
            Write-Host ('  [' + $i + '] ' + $cleanB)
        }
        $i++
    }
    Write-Host ''
    
    $choice = Read-Host '  Escolha o numero ou digite o nome'
    if ($choice -match '^\d+$' -and [int]$choice -ge 1 -and [int]$choice -le $branchList.Count) {
        $selected = $branchList[[int]$choice - 1].Trim()
        if ($selected -eq $current) {
            Write-Host 'Ja esta nesta branch' -ForegroundColor Yellow
        } else {
            git checkout $selected
        }
    } elseif ($choice) {
        git checkout $choice
    } else {
        Write-Host '  Operacao cancelada' -ForegroundColor Yellow
    }
}

function gdiff {
    param([string[]]$DiffArgs)
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    if ($DiffArgs) {
        git diff @DiffArgs
    } else {
        git diff
    }
}

function gnew {
    param([string]$Name, [string]$BaseBranch)
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    
    if (-not $Name) {
        $Name = Read-Host 'Nome da nova branch'
        if (-not $Name) {
            Write-Host 'Cancelado' -ForegroundColor Yellow
            return
        }
    }
    
    $current = Get-CurrentBranch
    
    if ($BaseBranch) {
        git checkout -b $Name $BaseBranch
        return
    }
    
    Write-Host ''
    Write-Host '  Criar a partir de:' -ForegroundColor Cyan
    Write-Host ('  [1] Branch atual: ' + $current) -ForegroundColor White
    Write-Host '  [2] main / master' -ForegroundColor White
    Write-Host '  [3] Outra branch' -ForegroundColor White
    Write-Host ''
    
    $choice = Read-Host '  Escolha [1]'
    switch ($choice) {
        '2' {
            $defaultB = 'main'
            git show-ref --verify --quiet refs/heads/main 2>$null
            if ($LASTEXITCODE -ne 0) {
                git show-ref --verify --quiet refs/heads/master 2>$null
                if ($LASTEXITCODE -eq 0) {
                    $defaultB = 'master'
                }
            }
            git checkout -b $Name $defaultB
        }
        '3' {
            $base = Read-Host 'Nome da branch base'
            if ($base) {
                git checkout -b $Name $base
            } else {
                git checkout -b $Name
            }
        }
        default {
            git checkout -b $Name
        }
    }
}

function ginit {
    param([string]$RepoName, [string]$DefaultBranch = 'main')
    Write-Host ''
    Write-Host '  Inicializar Repositorio Git' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    
    if (Test-GitRepo) {
        Write-Host '  Ja existe um repositorio Git aqui' -ForegroundColor Yellow
        $reinit = Read-Host '  Deseja reinicializar? [s/N]'
        if ($reinit -ne 's' -and $reinit -ne 'S') {
            Write-Host '  Cancelado' -ForegroundColor Yellow
            return
        }
    }
    
    if (-not $RepoName) {
        $RepoName = Read-Host 'Nome do repositorio [padrao: nome da pasta]'
        if (-not $RepoName) {
            $RepoName = Split-Path -Leaf (Get-Location)
        }
    }
    
    if (-not $DefaultBranch) {
        $DefaultBranch = 'main'
    }
    
    Write-Host ''
    Write-Host ('  Inicializando repositorio: ' + $RepoName) -ForegroundColor Cyan
    Write-Host ('  Branch padrao: ' + $DefaultBranch) -ForegroundColor Cyan
    Write-Host ''
    
    git init
    if ($LASTEXITCODE -eq 0) {
        git branch -M $DefaultBranch 2>$null
        
        # Verificar / criar .gitignore se nao existir
        if (-not (Test-Path ".gitignore")) {
            $createIgnore = Read-Host '  Criar .gitignore padrao para desenvolvimento? [S/n]'
            if ($createIgnore -ne 'n' -and $createIgnore -ne 'N') {
                $ignoreContent = @"
# ===========================
# Ambientes e Seguranca
# ===========================
.env
.env.*
!.env.example
*.pem
*.key

# ===========================
# Python
# ===========================
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
venv/
.venv/
env/
.pytest_cache/
.coverage
htmlcov/
dist/
build/
*.egg-info/

# ===========================
# Node
# ===========================
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# ===========================
# IDEs e OS
# ===========================
.vscode/
.idea/
.DS_Store
Thumbs.db
*.log
*.sqlite3
"@
                $ignoreContent | Out-File -FilePath ".gitignore" -Encoding utf8
                Write-Host '  .gitignore criado!' -ForegroundColor Green
            }
        }
        
        Write-Host '  Repositorio criado com sucesso!' -ForegroundColor Green
        
        $addRemote = Read-Host '  Adicionar remote origin? [s/N]'
        if ($addRemote -eq 's' -or $addRemote -eq 'S') {
            $url = Read-Host '  URL do repositorio remoto'
            if ($url) {
                git remote add origin $url
                Write-Host ('  Remote adicionado: ' + $url) -ForegroundColor Green
            }
        }
        
        $firstCommit = Read-Host '  Criar primeiro commit? [S/n]'
        if ($firstCommit -ne 'n' -and $firstCommit -ne 'N') {
            git add .
            $msg = Read-Host '  Mensagem do commit [feat: inicializa projeto]'
            if (-not $msg) {
                $msg = 'feat: inicializa projeto'
            }
            git commit -m $msg
            Write-Host '  Primeiro commit criado!' -ForegroundColor Green
            
            if ($addRemote -eq 's' -or $addRemote -eq 'S') {
                $pushNow = Read-Host '  Fazer push para origin agora? [s/N]'
                if ($pushNow -eq 's' -or $pushNow -eq 'S') {
                    git push -u origin $DefaultBranch
                }
            }
        }
        
        Write-Host ''
        Write-Host '  Repositorio pronto!' -ForegroundColor Green
        Write-Host '  Use gs para ver o status' -ForegroundColor Yellow
    } else {
        Write-Host '  Erro ao inicializar repositorio' -ForegroundColor Red
    }
}

# ============================================================
#  DOCKER
# ============================================================

function dps { param([string[]]$DockerArgs) if ($DockerArgs) { docker ps @DockerArgs } else { docker ps } }
function dpsa { param([string[]]$DockerArgs) if ($DockerArgs) { docker ps -a @DockerArgs } else { docker ps -a } }
function dimg { param([string[]]$DockerArgs) if ($DockerArgs) { docker images @DockerArgs } else { docker images } }
function dup { param([string[]]$DockerArgs) if ($DockerArgs) { docker compose up -d @DockerArgs } else { docker compose up -d } }
function ddown { param([string[]]$DockerArgs) if ($DockerArgs) { docker compose down @DockerArgs } else { docker compose down } }
function drestart { param([string[]]$DockerArgs) if ($DockerArgs) { docker compose restart @DockerArgs } else { docker compose restart } }
function dlogs { param([string[]]$DockerArgs) if ($DockerArgs) { docker compose logs -f @DockerArgs } else { docker compose logs -f } }

function dexec {
    param([string]$Container, [string]$Command = '/bin/sh')
    if ($Container) {
        docker exec -it $Container $Command
        return
    }
    $containers = docker ps --format '{{.Names}}' 2>$null
    if (-not $containers) {
        Write-Host 'Nenhum container ativo' -ForegroundColor Yellow
        return
    }
    Write-Host ''
    Write-Host '  Containers ativos:' -ForegroundColor Cyan
    $i = 1
    $containerList = @($containers)
    foreach ($c in $containerList) {
        Write-Host ('  [' + $i + '] ' + $c)
        $i++
    }
    Write-Host ''
    $choice = Read-Host '  Escolha o numero'
    if ($choice -match '^\d+$' -and [int]$choice -ge 1 -and [int]$choice -le $containerList.Count) {
        $selected = $containerList[[int]$choice - 1]
        Write-Host "Conectando a $selected..." -ForegroundColor Green
        docker exec -it $selected $Command
    } else {
        Write-Host '  Opcao invalida' -ForegroundColor Red
    }
}

function dclean {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param([switch]$Force)

    if ($Force -and -not $PSBoundParameters.ContainsKey('Confirm')) {
        $ConfirmPreference = 'None'
    }
    if (-not $PSCmdlet.ShouldProcess('Docker local', 'Remover containers parados, imagens nao utilizadas e volumes orfaos')) {
        return
    }

    try {
        Write-Host 'Limpando containers parados...' -ForegroundColor Yellow
        Invoke-DevExternal -Command 'docker' -Arguments @('container', 'prune', '-f')
        Write-Host 'Limpando imagens nao utilizadas...' -ForegroundColor Yellow
        Invoke-DevExternal -Command 'docker' -Arguments @('image', 'prune', '-f')
        Write-Host 'Limpando volumes orfaos...' -ForegroundColor Yellow
        Invoke-DevExternal -Command 'docker' -Arguments @('volume', 'prune', '-f')
        Write-Host 'Concluido!' -ForegroundColor Green
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

function dinit {
    Write-Host ''
    Write-Host '  Gerar Arquivos Docker Personalizados' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    
    if ((Test-Path 'Dockerfile') -or (Test-Path 'docker-compose.yml')) {
        $ovr = Read-Host '  Arquivos Dockerfile/docker-compose ja existem. Sobrescrever? [s/N]'
        if ($ovr -ne 's' -and $ovr -ne 'S') {
            Write-Host '  Operacao cancelada' -ForegroundColor Yellow
            return
        }
    }
    
    $projectType = Get-ProjectType
    $appName = Get-EnvVar "APP_NAME"
    $appPort = Get-EnvVar "APP_PORT"
    $dbHost = Get-EnvVar "DB_HOST"
    $dbPort = Get-EnvVar "DB_PORT"
    $dbName = Get-EnvVar "DB_NAME"
    $dbUser = Get-EnvVar "DB_USER"
    $dbPassword = Get-EnvVar "DB_PASSWORD"
    $redisUrl = Get-EnvVar "REDIS_URL"
    
    if (-not $appName) {
        $appName = Read-Host 'Nome da aplicacao [meu-app]'
        if (-not $appName) { $appName = "meu-app" }
    } else {
        Write-Host ('  Nome detectado do .env: ' + $appName) -ForegroundColor Green
    }
    
    Write-Host ''
    Write-Host '  Tipo de projeto detectado:' -ForegroundColor Cyan
    switch ($projectType) {
        "django" { Write-Host '    Django (manage.py encontrado)' -ForegroundColor Green }
        "python" { Write-Host '    Python (requirements.txt/pyproject.toml encontrado)' -ForegroundColor Green }
        "node" { Write-Host '    Node.js (package.json encontrado)' -ForegroundColor Green }
        "java" { Write-Host '    Java (pom.xml encontrado)' -ForegroundColor Green }
        "go" { Write-Host '    Go (go.mod encontrado)' -ForegroundColor Green }
        default { Write-Host '    Generico / Python' -ForegroundColor Yellow }
    }
    Write-Host ''
    
    if ($projectType -eq "django" -or $projectType -eq "python" -or $projectType -eq "unknown") {
        $pythonVersion = Get-PythonVersion
        Write-Host ('  Versao Python detectada: ' + $pythonVersion) -ForegroundColor Green
        
        if (-not $appPort) {
            $appPort = Read-Host 'Porta da aplicacao [8000]'
            if (-not $appPort) { $appPort = "8000" }
        } else {
            Write-Host ('  Porta detectada do .env: ' + $appPort) -ForegroundColor Green
        }
        
        $useDb = "n"
        if ($dbHost -or $dbName) {
            Write-Host ('  Banco de dados detectado no .env: ' + $dbName) -ForegroundColor Green
            $useDb = "s"
        } else {
            $useDb = Read-Host '  Incluir PostgreSQL? [s/N]'
            if ($useDb -eq "s" -or $useDb -eq "S") {
                $dbPort = Read-Host '    Porta do PostgreSQL [5432]'
                if (-not $dbPort) { $dbPort = "5432" }
                $dbName = Read-Host '    Nome do banco [app_db]'
                if (-not $dbName) { $dbName = "app_db" }
                $dbUser = Read-Host '    Usuario [postgres]'
                if (-not $dbUser) { $dbUser = "postgres" }
                $dbPassword = Read-Host '    Senha [postgres]'
                if (-not $dbPassword) { $dbPassword = "postgres" }
            }
        }
        
        $useRedis = "n"
        if ($redisUrl) {
            Write-Host ('  Redis detectado no .env: ' + $redisUrl) -ForegroundColor Green
            $useRedis = "s"
        } else {
            $rChoice = Read-Host '  Incluir Redis? [s/N]'
            if ($rChoice -eq 's' -or $rChoice -eq 'S') {
                $useRedis = "s"
            }
        }
        
        Write-Host ''
        Write-Host '  Gerando Dockerfile...' -ForegroundColor Cyan
        
        $cmdEntry = if ($projectType -eq "django") {
            'CMD ["python", "manage.py", "runserver", "0.0.0.0:' + $appPort + '"]'
        } else {
            'CMD ["python", "main.py"]'
        }
        
        $dockerfile = @"
FROM python:$pythonVersion-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt* .
RUN if [ -f requirements.txt ]; then pip install --no-cache-dir -r requirements.txt; fi

COPY . .

EXPOSE $appPort

$cmdEntry
"@
        $dockerfile | Out-File -FilePath "Dockerfile" -Encoding utf8
        Write-Host '  Dockerfile criado!' -ForegroundColor Green
        
        Write-Host '  Gerando docker-compose.yml...' -ForegroundColor Cyan
        
        $depsList = @()
        if ($useDb -eq "s" -or $useDb -eq "S") { $depsList += "      - db" }
        if ($useRedis -eq "s" -or $useRedis -eq "S") { $depsList += "      - redis" }

        if (($useDb -eq 's' -or $useDb -eq 'S') -and -not (Test-Path '.env')) {
            @"
APP_NAME=$appName
APP_PORT=$appPort
DB_HOST=db
DB_PORT=$dbPort
DB_NAME=$dbName
DB_USER=$dbUser
DB_PASSWORD=$dbPassword
"@ | Out-File -FilePath '.env' -Encoding utf8
            Write-Host '  .env criado para as credenciais locais do Docker; mantenha-o fora do Git.' -ForegroundColor Yellow
        }
        
        $envFileBlock = if (Test-Path '.env') { "    env_file:`n      - .env`n" } else { '' }
        $compose = @"
services:
  app:
    build: .
    ports:
      - "$appPort`:$appPort"
$envFileBlock    volumes:
      - .:/app
    restart: unless-stopped
"@
        if ($depsList.Count -gt 0) {
            $compose += "`n    depends_on:`n" + ($depsList -join "`n")
        }
        
        if ($useDb -eq "s" -or $useDb -eq "S") {
            $compose += @"

  db:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: `${DB_NAME:-$dbName}
      POSTGRES_USER: `${DB_USER:-$dbUser}
      POSTGRES_PASSWORD: `${DB_PASSWORD:?defina DB_PASSWORD no ambiente ou .env}
    ports:
      - "$dbPort`:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    restart: unless-stopped
"@
        }
        
        if ($useRedis -eq "s" -or $useRedis -eq "S") {
            $compose += @"

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    restart: unless-stopped
"@
        }
        
        if ($useDb -eq "s" -or $useDb -eq "S") {
            $compose += @"

volumes:
  postgres_data:
"@
        }
        
        $compose | Out-File -FilePath "docker-compose.yml" -Encoding utf8
        Write-Host '  docker-compose.yml criado!' -ForegroundColor Green
        
        $dockerignore = @"
.git
.gitignore
.env
.env.*
*.md
.vscode
.idea
__pycache__
*.pyc
*.pyo
*.pyd
.Python
venv/
.venv/
env/
dist/
build/
.pytest_cache/
.coverage
htmlcov/
"@
        $dockerignore | Out-File -FilePath ".dockerignore" -Encoding utf8
        Write-Host '  .dockerignore criado!' -ForegroundColor Green
        
    } elseif ($projectType -eq "node") {
        if (-not $appPort) {
            $appPort = Read-Host 'Porta da aplicacao [3000]'
            if (-not $appPort) { $appPort = "3000" }
        }
        
        $dockerfile = @"
FROM node:20-alpine

WORKDIR /app

COPY package*.json ./

RUN npm install

COPY . .

EXPOSE $appPort

CMD ["npm", "start"]
"@
        $dockerfile | Out-File -FilePath "Dockerfile" -Encoding utf8
        Write-Host '  Dockerfile criado!' -ForegroundColor Green
        
        $envFileBlock = if (Test-Path '.env') { "    env_file:`n      - .env`n" } else { '' }
        $compose = @"
services:
  app:
    build: .
    ports:
      - "$appPort`:$appPort"
$envFileBlock    volumes:
      - .:/app
      - /app/node_modules
    restart: unless-stopped
"@
        $compose | Out-File -FilePath "docker-compose.yml" -Encoding utf8
        Write-Host '  docker-compose.yml criado!' -ForegroundColor Green
        
        $dockerignore = @"
node_modules
npm-debug.log
yarn-error.log
.git
.gitignore
.env
.env.*
*.md
.vscode
.idea
coverage/
dist/
build/
"@
        $dockerignore | Out-File -FilePath ".dockerignore" -Encoding utf8
        Write-Host '  .dockerignore criado!' -ForegroundColor Green
    } else {
        Write-Host "Geracao Docker ainda nao implementada para projetos $projectType." -ForegroundColor Red
        Write-Host 'Crie os arquivos manualmente ou use um projeto Python/Node suportado.' -ForegroundColor Yellow
        return
    }
    
    Write-Host ''
    Write-Host '  Arquivos Docker configurados com sucesso!' -ForegroundColor Green
    Write-Host '  Use dup para iniciar containers ou dlogs para monitorar' -ForegroundColor Yellow
    Write-Host ''
}

# ============================================================
#  .ENV
# ============================================================

function env-new {
    param([string]$TargetFile = '.env')
    $template = @"
# ===========================
# Configuracao da Aplicacao
# ===========================
APP_NAME=meu-app
APP_ENV=development
APP_DEBUG=true
APP_PORT=8000

# ===========================
# Banco de Dados
# ===========================
DB_HOST=localhost
DB_PORT=5432
DB_NAME=meu_banco
DB_USER=usuario
DB_PASSWORD=senha_secreta

# ===========================
# Autenticacao & Seguranca
# ===========================
SECRET_KEY=$( [System.Guid]::NewGuid().ToString('N') + [System.Guid]::NewGuid().ToString('N') )
JWT_SECRET=$( [System.Guid]::NewGuid().ToString('N') )

# ===========================
# Servicos Externos
# ===========================
API_KEY=sua-api-key
REDIS_URL=redis://localhost:6379
"@

    if (Test-Path $TargetFile) {
        $overwrite = Read-Host "$TargetFile ja existe. Sobrescrever? (s/N)"
        if ($overwrite -ne 's' -and $overwrite -ne 'S') {
            Write-Host 'Cancelado' -ForegroundColor Yellow
            return
        }
    }
    $template | Out-File -FilePath $TargetFile -Encoding utf8
    Write-Host "$TargetFile criado com sucesso!" -ForegroundColor Green
}

function env-edit {
    param([string]$File = '.env')
    if (-not (Test-Path $File)) {
        Write-Host "$File nao encontrado. Use env-new para criar" -ForegroundColor Yellow
        return
    }
    $editor = $env:EDITOR
    if (-not $editor) {
        if (Get-Command code -ErrorAction SilentlyContinue) {
            $editor = 'code'
        } else {
            $editor = 'notepad'
        }
    }
    Start-Process $editor -ArgumentList $File
}

function env-show {
    param([string]$File = '.env')
    if (-not (Test-Path $File)) {
        Write-Host "$File nao encontrado" -ForegroundColor Yellow
        return
    }
    Get-Content $File | ForEach-Object {
        $line = $_
        if ($line -match '^\s*#') {
            Write-Host $line -ForegroundColor DarkGray
        } elseif ($line -match '^([^=]+)=(.*)$') {
            $k = $Matches[1].Trim()
            $v = $Matches[2].Trim()
            if ($k -match '(?i)(PASSWORD|PASS|PWD|SECRET|KEY|TOKEN|AUTH|CREDENTIAL|PRIVATE|DATABASE_URL|DB_URL|DSN|CONNECTION_STRING|COOKIE)') {
                Write-Host "$k=" -NoNewline -ForegroundColor Cyan
                Write-Host '********' -ForegroundColor Yellow
            } else {
                Write-Host "$k=" -NoNewline -ForegroundColor Cyan
                Write-Host $v -ForegroundColor White
            }
        } else {
            Write-Host $line
        }
    }
}

function env-copy {
    param([string]$Source = '.env.example', [string]$Target = '.env')
    if (-not (Test-Path $Source)) {
        Write-Host "$Source nao encontrado" -ForegroundColor Yellow
        return
    }
    if (Test-Path $Target) {
        $ovr = Read-Host "$Target ja existe. Sobrescrever? [s/N]"
        if ($ovr -ne 's' -and $ovr -ne 'S') {
            Write-Host 'Operacao cancelada' -ForegroundColor Yellow
            return
        }
    }
    Copy-Item $Source $Target -Force
    Write-Host "$Target copiado de $Source" -ForegroundColor Green
}

function env-check {
    [CmdletBinding()]
    param(
        [string]$File = '.env',
        [string]$ExampleFile = '.env.example',
        [switch]$Strict,
        [switch]$PassThru
    )

    $issues = [System.Collections.Generic.List[string]]::new()
    $warnings = [System.Collections.Generic.List[string]]::new()
    $missingKeys = @()
    $extraKeys = @()
    $placeholderKeys = @()
    $duplicateKeys = @()

    $envData = $null
    $exampleData = $null
    if (-not (Test-Path -LiteralPath $File -PathType Leaf)) {
        $issues.Add("Arquivo nao encontrado: $File")
    } else {
        $envData = Get-EnvFileData -Path $File
        $placeholderKeys = @($envData.PlaceholderKeys)
        $duplicateKeys = @($envData.DuplicateKeys)
    }
    if (-not (Test-Path -LiteralPath $ExampleFile -PathType Leaf)) {
        $issues.Add("Arquivo de referencia nao encontrado: $ExampleFile")
    } else {
        $exampleData = Get-EnvFileData -Path $ExampleFile
    }

    if ($envData -and $exampleData) {
        $missingKeys = @($exampleData.Keys | Where-Object { $envData.Keys -notcontains $_ } | Sort-Object)
        $extraKeys = @($envData.Keys | Where-Object { $exampleData.Keys -notcontains $_ } | Sort-Object)
        if ($missingKeys.Count) { $issues.Add("Chaves ausentes: $($missingKeys -join ', ')") }
        if ($extraKeys.Count) {
            $message = "Chaves extras: $($extraKeys -join ', ')"
            if ($Strict) { $issues.Add($message) } else { $warnings.Add($message) }
        }
    }

    if ($placeholderKeys.Count) {
        $message = "Valores vazios ou placeholders nas chaves: $($placeholderKeys -join ', ')"
        if ($Strict) { $issues.Add($message) } else { $warnings.Add($message) }
    }
    if ($duplicateKeys.Count) {
        $message = "Chaves duplicadas: $($duplicateKeys -join ', ')"
        if ($Strict) { $issues.Add($message) } else { $warnings.Add($message) }
    }

    $trackedRiskFiles = @()
    $inGitRepo = (Get-Command git -ErrorAction SilentlyContinue) -and (Test-GitRepo)
    if ($inGitRepo) {
        $trackedRiskFiles = @(Get-TrackedRiskFiles)
        if ((Test-GitTrackedFile -Path $File) -and $trackedRiskFiles -notcontains $File) {
            $trackedRiskFiles = @($trackedRiskFiles + $File | Sort-Object -Unique)
        }
        if ($trackedRiskFiles.Count) {
            $issues.Add("Possiveis arquivos sensiveis rastreados pelo Git: $($trackedRiskFiles -join ', ')")
        }
        if (-not (Test-GitIgnoredFile -Path $File)) {
            $warnings.Add("O arquivo $File nao esta protegido pelas regras de ignore do Git.")
        }
    }

    $result = [pscustomobject]@{
        IsValid = ($issues.Count -eq 0)
        File = $File
        ExampleFile = $ExampleFile
        MissingKeys = @($missingKeys)
        ExtraKeys = @($extraKeys)
        PlaceholderKeys = @($placeholderKeys)
        DuplicateKeys = @($duplicateKeys)
        TrackedRiskFiles = @($trackedRiskFiles)
        Issues = @($issues)
        Warnings = @($warnings)
    }

    Write-Host ''
    Write-Host '  Verificacao do ambiente' -ForegroundColor Cyan
    Write-Host "  Arquivo:    $File" -ForegroundColor White
    Write-Host "  Referencia: $ExampleFile" -ForegroundColor White
    Write-Host ("  Ausentes:   {0}" -f $(if ($missingKeys.Count) { $missingKeys -join ', ' } else { 'nenhuma' })) -ForegroundColor $(if ($missingKeys.Count) { 'Red' } else { 'Green' })
    Write-Host ("  Extras:     {0}" -f $(if ($extraKeys.Count) { $extraKeys -join ', ' } else { 'nenhuma' })) -ForegroundColor $(if ($extraKeys.Count) { 'Yellow' } else { 'Green' })
    Write-Host ("  Placeholders: {0}" -f $(if ($placeholderKeys.Count) { $placeholderKeys -join ', ' } else { 'nenhum' })) -ForegroundColor $(if ($placeholderKeys.Count) { 'Yellow' } else { 'Green' })
    Write-Host ("  Riscos Git: {0}" -f $(if ($trackedRiskFiles.Count) { $trackedRiskFiles -join ', ' } else { 'nenhum' })) -ForegroundColor $(if ($trackedRiskFiles.Count) { 'Red' } else { 'Green' })
    $statusColor = if ($result.IsValid) { 'Green' } else { 'Red' }
    $statusText = if ($result.IsValid) { 'VALIDO' } else { 'INVALIDO' }
    Write-Host "  Resultado: $statusText ($($issues.Count) problemas; $($warnings.Count) avisos)" -ForegroundColor $statusColor
    Write-Host ''

    if ($PassThru) { return $result }
}

# ============================================================
#  DEV
# ============================================================

function serve {
    param([int]$Port = 8000)
    Enable-Venv | Out-Null
    
    if (Test-Path "manage.py") {
        Write-Host "Detectado: Django (Porta $Port)" -ForegroundColor Cyan
        python manage.py runserver "0.0.0.0:$Port"
    } elseif (Test-Path "package.json") {
        try {
            $pkg = Get-Content "package.json" -Raw | ConvertFrom-Json
            if ($pkg.scripts.dev) {
                Write-Host 'Detectado: Node.js (npm run dev)' -ForegroundColor Cyan
                npm run dev
            } elseif ($pkg.scripts.start) {
                Write-Host 'Detectado: Node.js (npm start)' -ForegroundColor Cyan
                npm start
            } else {
                Write-Host 'Nenhum script dev/start encontrado em package.json' -ForegroundColor Yellow
            }
        } catch {
            npm start
        }
    } elseif (Test-Path "main.py") {
        Write-Host "Detectado: FastAPI/Uvicorn (Porta $Port)" -ForegroundColor Cyan
        uvicorn main:app --reload --port $Port --host 0.0.0.0
    } elseif (Test-Path "app.py") {
        Write-Host "Detectado: Flask (Porta $Port)" -ForegroundColor Cyan
        $env:FLASK_RUN_PORT = $Port
        flask run --port $Port --host 0.0.0.0
    } elseif (Test-Path "index.html") {
        Write-Host "Detectado: HTML estatico (Porta $Port)" -ForegroundColor Cyan
        python -m http.server $Port
    } else {
        Write-Host "Servindo diretorio atual na porta $Port..." -ForegroundColor Cyan
        python -m http.server $Port
    }
}

function deps {
    Enable-Venv | Out-Null
    if (Test-Path "requirements.txt") {
        Write-Host 'Instalando dependencias Python...' -ForegroundColor Cyan
        if (Get-Command uv -ErrorAction SilentlyContinue) {
            Write-Host 'Usando uv pip (ultrarrapido)...' -ForegroundColor Green
            uv pip install -r requirements.txt
        } else {
            pip install -r requirements.txt
        }
    } elseif (Test-Path "pnpm-lock.yaml") {
        Write-Host 'Instalando dependencias com pnpm...' -ForegroundColor Cyan
        pnpm install
    } elseif (Test-Path "yarn.lock") {
        Write-Host 'Instalando dependencias com yarn...' -ForegroundColor Cyan
        yarn install
    } elseif (Test-Path "package.json") {
        Write-Host 'Instalando dependencias Node.js com npm...' -ForegroundColor Cyan
        npm install
    } elseif (Test-Path "Pipfile") {
        Write-Host 'Instalando com pipenv...' -ForegroundColor Cyan
        pipenv install
    } elseif (Test-Path "pyproject.toml") {
        if (Get-Command poetry -ErrorAction SilentlyContinue) {
            Write-Host 'Instalando com poetry...' -ForegroundColor Cyan
            poetry install
        } elseif (Get-Command uv -ErrorAction SilentlyContinue) {
            Write-Host 'Instalando com uv...' -ForegroundColor Cyan
            uv pip install -e .
        } else {
            pip install -e .
        }
    } else {
        Write-Host 'Nenhum gerenciador de dependencias detectado' -ForegroundColor Yellow
    }
}

function mkproj {
    param([string]$Name, [switch]$WithDocker)
    if (-not $Name) {
        $Name = Read-Host 'Nome do projeto (Enter para criar na pasta atual)'
    }
    if (-not $Name) {
        $basePath = '.'
        $displayName = (Get-Location | Split-Path -Leaf)
        Write-Host ('Criando estrutura na pasta atual: ' + $displayName) -ForegroundColor Cyan
    } else {
        $basePath = $Name
        $displayName = $Name
        New-Item -ItemType Directory -Path $Name -Force | Out-Null
    }
    
    New-Item -ItemType Directory -Path (Join-Path $basePath 'src') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $basePath 'tests') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $basePath 'docs') -Force | Out-Null
    
    $readmePath = Join-Path $basePath 'README.md'
    if (-not (Test-Path $readmePath)) {
        "# $displayName`n`nProjeto criado com DevShortcuts." | Out-File -FilePath $readmePath -Encoding utf8
    }
    
    $gitignoreTemplate = @"
# ===========================
# Ambientes e Seguranca
# ===========================
.env
.env.*
!.env.example
*.pem
*.key

# ===========================
# Python
# ===========================
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
dist/
wheels/
*.egg-info/
venv/
.venv/
env/
.pytest_cache/
.coverage
htmlcov/
.mypy_cache/
.ruff_cache/

# ===========================
# Node.js
# ===========================
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*
.npm
.yarn

# ===========================
# IDEs & OS
# ===========================
.vscode/
.idea/
*.swp
*.swo
.DS_Store
Thumbs.db
*.log
*.sqlite3
"@
    $gitignorePath = Join-Path $basePath '.gitignore'
    if (-not (Test-Path $gitignorePath)) {
        $gitignoreTemplate | Out-File -FilePath $gitignorePath -Encoding utf8
    }
    
    $envTemplate = @"
APP_NAME=$displayName
APP_ENV=development
APP_DEBUG=true
APP_PORT=8000

DB_HOST=localhost
DB_PORT=5432
DB_NAME=${displayName}_db
DB_USER=postgres
DB_PASSWORD=postgres

SECRET_KEY=$( [System.Guid]::NewGuid().ToString('N') )
"@
    $envPath = Join-Path $basePath '.env.example'
    if (-not (Test-Path $envPath)) {
        $envTemplate | Out-File -FilePath $envPath -Encoding utf8
    }
    
    if (-not $WithDocker) {
        $dockerChoice = Read-Host 'Incluir suporte Docker? (s/N)'
        if ($dockerChoice -eq 's' -or $dockerChoice -eq 'S') {
            $WithDocker = $true
        }
    }
    
    if ($WithDocker) {
        $dockerfilePath = Join-Path $basePath 'Dockerfile'
        $composePath = Join-Path $basePath 'docker-compose.yml'
        
        $dockerfileTemplate = @"
FROM python:3.11-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt* .
RUN if [ -f requirements.txt ]; then pip install --no-cache-dir -r requirements.txt; fi

COPY . .

EXPOSE 8000

CMD ["python", "src/main.py"]
"@
        $composeTemplate = @"
services:
  app:
    build: .
    container_name: $displayName
    ports:
      - "8000:8000"
    env_file:
      - .env
    volumes:
      - .:/app
    restart: unless-stopped
"@
        $dockerfileTemplate | Out-File -FilePath $dockerfilePath -Encoding utf8
        $composeTemplate | Out-File -FilePath $composePath -Encoding utf8
    }
    
    Write-Host ''
    Write-Host ('Projeto [' + $displayName + '] criado com sucesso!') -ForegroundColor Green
    Write-Host ('  ' + $displayName + '/')
    Write-Host '  ├── src/'
    Write-Host '  ├── tests/'
    Write-Host '  ├── docs/'
    Write-Host '  ├── README.md'
    Write-Host '  ├── .gitignore'
    Write-Host '  ├── .env.example'
    if ($WithDocker) {
        Write-Host '  ├── Dockerfile'
        Write-Host '  └── docker-compose.yml'
    }
    Write-Host ''
}

function pyvenv {
    param([string]$Name = '.venv')
    if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
        Write-Host 'Python nao encontrado no PATH' -ForegroundColor Red
        return
    }
    if (-not (Test-Path $Name)) {
        Write-Host "Criando virtualenv ($Name)..." -ForegroundColor Cyan
        try {
            if (Get-Command uv -ErrorAction SilentlyContinue) {
                Invoke-DevExternal -Command 'uv' -Arguments @('venv', $Name)
            } else {
                Invoke-DevExternal -Command 'python' -Arguments @('-m', 'venv', $Name)
            }
        } catch {
            Write-Host $_.Exception.Message -ForegroundColor Red
            return
        }
    }
    $activateScript = Join-Path $Name 'Scripts\Activate.ps1'
    if (-not (Test-Path -LiteralPath $activateScript -PathType Leaf)) {
        Write-Host "O caminho [$Name] nao e um virtualenv Windows valido." -ForegroundColor Red
        return
    }
    Write-Host "Ativando virtualenv ($Name)..." -ForegroundColor Green
    . $activateScript
}

function port {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    param([string]$PortNumber, [switch]$Kill)
    if (-not $PortNumber) {
        $PortNumber = Read-Host 'Numero da porta'
    }
    if (-not ($PortNumber -match '^\d+$') -or [int64]$PortNumber -lt 1 -or [int64]$PortNumber -gt 65535) {
        Write-Host 'Porta invalida' -ForegroundColor Red
        return
    }
    
    $p = [int]$PortNumber
    Write-Host ''
    Write-Host "  Inspecionando conexoes na porta $p..." -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    
    $found = $false
    $pidsToKill = @()
    
    try {
        $conns = Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue
        if ($conns) {
            $found = $true
            foreach ($conn in $conns) {
                $pidNum = $conn.OwningProcess
                $procName = "Desconhecido"
                $procPath = ""
                try {
                    $proc = Get-Process -Id $pidNum -ErrorAction SilentlyContinue
                    if ($proc) {
                        $procName = $proc.ProcessName
                        $procPath = $proc.Path
                    }
                } catch {
                    Write-Verbose "Nao foi possivel consultar detalhes do PID ${pidNum}: $($_.Exception.Message)"
                }
                
                Write-Host "  Estado:       " -NoNewline -ForegroundColor DarkGray
                Write-Host "$($conn.State)" -ForegroundColor Yellow
                Write-Host "  Processo:     " -NoNewline -ForegroundColor DarkGray
                Write-Host "$procName (PID: $pidNum)" -ForegroundColor Green
                if ($procPath) {
                    Write-Host "  Caminho:      " -NoNewline -ForegroundColor DarkGray
                    Write-Host "$procPath" -ForegroundColor DarkGray
                }
                Write-Host "  Endereco:     " -NoNewline -ForegroundColor DarkGray
                Write-Host "$($conn.LocalAddress):$($conn.LocalPort)" -ForegroundColor White
                Write-Host ''
                
                if ($pidNum -gt 0 -and $pidsToKill -notcontains $pidNum) {
                    $pidsToKill += $pidNum
                }
            }
        }
    } catch {
        Write-Verbose "Get-NetTCPConnection indisponivel: $($_.Exception.Message)"
    }
    
    if (-not $found) {
        $netstatOutput = netstat -ano | Select-String (':' + $p + '\s+.*LISTENING\s+\d+\s*$')
        if ($netstatOutput) {
            $found = $true
            Write-Host '  Conexoes encontradas via netstat:' -ForegroundColor Yellow
            $netstatOutput | ForEach-Object {
                Write-Host ('    ' + $_.Line.Trim()) -ForegroundColor White
                if ($_.Line -match '\s+(\d+)\s*$') {
                    $rawPid = [int]$Matches[1]
                    if ($rawPid -gt 0 -and $pidsToKill -notcontains $rawPid) {
                        $pidsToKill += $rawPid
                    }
                }
            }
            Write-Host ''
        }
    }
    
    if (-not $found) {
        Write-Host "  Nenhum processo escutando na porta $p." -ForegroundColor Green
        Write-Host ''
        return
    }
    
    if ($pidsToKill.Count -gt 0) {
        if ($Kill) {
            $killedCount = 0
            foreach ($procId in $pidsToKill) {
                Write-Host "  Encerrando processo PID $procId..." -ForegroundColor Yellow
                if ($PSCmdlet.ShouldProcess("PID $procId", "Encerrar processo que escuta na porta $p")) {
                    Stop-Process -Id $procId -Force -ErrorAction Stop
                    $killedCount++
                }
            }
            if ($killedCount -gt 0) {
                Write-Host "  $killedCount processo(s) finalizado(s) com sucesso!" -ForegroundColor Green
            }
        } else {
            $killChoice = Read-Host '  Deseja encerrar o(s) processo(s) nesta porta? [s/N]'
            if ($killChoice -eq 's' -or $killChoice -eq 'S') {
                $killedCount = 0
                foreach ($procId in $pidsToKill) {
                    Write-Host "  Encerrando processo PID $procId..." -ForegroundColor Yellow
                    if ($PSCmdlet.ShouldProcess("PID $procId", "Encerrar processo que escuta na porta $p")) {
                        Stop-Process -Id $procId -Force -ErrorAction Stop
                        $killedCount++
                    }
                }
                if ($killedCount -gt 0) {
                    Write-Host "  $killedCount processo(s) finalizado(s) com sucesso!" -ForegroundColor Green
                }
            }
        }
    }
    Write-Host ''
}

# ============================================================
#  SISTEMA
# ============================================================

function myip {
    Write-Host ''
    Write-Host '  IP Local (IPv4): ' -ForegroundColor Cyan -NoNewline
    try {
        $localAddresses = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue
        $localAddress = $localAddresses | Where-Object { $_.InterfaceAlias -notmatch 'Loopback' -and $_.IPAddress -ne '127.0.0.1' -and $_.IPAddress -notmatch '^169\.254' } | Select-Object -First 1
        $local = $localAddress.IPAddress
        if ($local) {
            Write-Host $local -ForegroundColor Green
        } else {
            Write-Host 'Nao identificado' -ForegroundColor Yellow
        }
    } catch {
        Write-Host 'Nao identificado' -ForegroundColor Yellow
    }

    Write-Host '  IP Publico:      ' -ForegroundColor Cyan -NoNewline
    try {
        $public = (Invoke-RestMethod -Uri "https://api.ipify.org" -TimeoutSec 3 -ErrorAction Stop).Trim()
        Write-Host $public -ForegroundColor Green
    } catch {
        Write-Host '[offline ou indisponivel]' -ForegroundColor DarkGray
    }
    Write-Host ''
}

function flush-dns {
    Write-Host 'Limpando cache DNS...' -ForegroundColor Yellow
    try {
        Invoke-DevExternal -Command 'ipconfig' -Arguments @('/flushdns')
        Write-Host 'Cache DNS liberado com sucesso!' -ForegroundColor Green
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

function sysinfo {
    Write-Host ''
    Write-Host '  Informacoes do Sistema' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''

    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
        $cpu = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
        $ram = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
        $ramFree = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
        $ramUsed = [math]::Round($ram - $ramFree, 2)
        $ramPercent = [math]::Round(($ramUsed / $ram) * 100, 1)

        Write-Host ('  SO:      ' + $os.Caption + ' (' + $os.Version + ')') -ForegroundColor White
        Write-Host ('  CPU:     ' + $cpu.Name.Trim()) -ForegroundColor White
        Write-Host ("  RAM:     $ramUsed GB / $ram GB (${ramPercent}% em uso - Livre: $ramFree GB)") -ForegroundColor White

        Write-Host ''
        Write-Host '  Armazenamento:' -ForegroundColor Cyan
        Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction SilentlyContinue | ForEach-Object {
            $total = [math]::Round($_.Size / 1GB, 1)
            $free = [math]::Round($_.FreeSpace / 1GB, 1)
            $used = [math]::Round($total - $free, 1)
            $pct = if ($total -gt 0) { [math]::Round(($used / $total) * 100, 1) } else { 0 }
            Write-Host ('    Unidade ' + $_.DeviceID + ' ') -ForegroundColor Yellow -NoNewline
            Write-Host ("$used GB / $total GB ($pct% usado - Livre: $free GB)") -ForegroundColor White
        }
    } catch {
        Write-Host "  Erro ao obter metricas CIM: $($_.Exception.Message)" -ForegroundColor Red
    }
    Write-Host ''
}

function recycle {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param([switch]$Force)

    if ($Force -and -not $PSBoundParameters.ContainsKey('Confirm')) {
        $ConfirmPreference = 'None'
    }
    if (-not $PSCmdlet.ShouldProcess('Lixeira do Windows', 'Esvaziar permanentemente')) {
        return
    }
    Write-Host 'Esvaziando a lixeira do Windows...' -ForegroundColor Yellow
    Clear-RecycleBin -Force -ErrorAction Stop
    Write-Host 'Lixeira limpa!' -ForegroundColor Green
}

function path-edit {
    Write-Host ''
    Write-Host '  PATH configurado atualmente:' -ForegroundColor Cyan
    $env:PATH -split ';' | Where-Object { $_.Trim() } | ForEach-Object { Write-Host ('    ' + $_) -ForegroundColor DarkGray }
    Write-Host ''
    $open = Read-Host '  Abrir editor de variaveis de ambiente do Windows? [s/N]'
    if ($open -eq 's' -or $open -eq 'S') {
        Start-Process rundll32.exe -ArgumentList 'sysdm.cpl,EditEnvironmentVariables'
    }
}

# ============================================================
#  WEB DEV
# ============================================================

function dj-start {
    param([string]$Name)
    if (-not $Name) {
        $Name = Read-Host 'Nome do projeto Django'
    }
    if (-not $Name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    
    if (-not (Get-Command django-admin -ErrorAction SilentlyContinue)) {
        Write-Host 'django-admin nao encontrado. Certifique-se de ativar o venv ou instalar o Django:' -ForegroundColor Yellow
        Write-Host '  pip install django' -ForegroundColor White
        return
    }
    
    Write-Host "Criando projeto Django [$Name]..." -ForegroundColor Cyan
    django-admin startproject $Name
    if ($LASTEXITCODE -ne 0) { return }
    
    $projectDir = $Name
    Write-Host 'Criando estrutura adicional (apps, static, templates, media)...' -ForegroundColor Cyan
    New-Item -ItemType Directory -Path (Join-Path $projectDir 'apps') -Force | Out-Null
    New-Item -ItemType File -Path (Join-Path $projectDir 'apps\__init__.py') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $projectDir 'static') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $projectDir 'templates') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $projectDir 'media') -Force | Out-Null
    
    Write-Host ''
    Write-Host "Projeto Django [$Name] criado com sucesso!" -ForegroundColor Green
    Write-Host "  Execute: cd $Name; python manage.py runserver" -ForegroundColor Yellow
    Write-Host ''
}

function dj-app {
    param([string]$Name)
    if (-not (Test-Path "manage.py")) {
        Write-Host 'Erro: manage.py nao encontrado. Execute dentro da raiz do projeto Django.' -ForegroundColor Red
        return
    }
    if (-not $Name) {
        $Name = Read-Host 'Nome do app Django'
    }
    if (-not $Name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    
    Write-Host "Criando app Django [$Name]..." -ForegroundColor Cyan
    python manage.py startapp $Name
    if ($LASTEXITCODE -ne 0) { return }
    
    # Criar estrutura correta: <app>/templates/<app>/
    New-Item -ItemType Directory -Path "$Name\templates\$Name" -Force | Out-Null
    New-Item -ItemType File -Path "$Name\urls.py" -Force | Out-Null
    
    Write-Host "App Django [$Name] configurado com sucesso!" -ForegroundColor Green
    Write-Host "  Nao esqueca de registrar '$Name' em INSTALLED_APPS no settings.py" -ForegroundColor Yellow
}

function flask-new {
    [CmdletBinding(SupportsShouldProcess)]
    param([string]$Name, [switch]$Force)
    if (-not $Name) {
        $Name = Read-Host 'Nome do projeto Flask'
    }
    if (-not $Name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    
    if ((Test-Path -LiteralPath $Name) -and (Get-ChildItem -LiteralPath $Name -Force -ErrorAction SilentlyContinue) -and -not $Force) {
        Write-Host "Destino [$Name] ja existe e nao esta vazio. Use -Force para atualizar os arquivos gerados." -ForegroundColor Red
        return
    }
    if (-not $PSCmdlet.ShouldProcess($Name, 'Criar estrutura Flask')) { return }
    New-Item -ItemType Directory -Path $Name -Force | Out-Null
    
    $appTemplate = @"
from flask import Flask, jsonify

app = Flask(__name__)

@app.route('/')
def index():
    return jsonify({'message': 'Hello, Flask!', 'status': 'ok'})

@app.route('/health')
def health():
    return jsonify({'status': 'healthy'})

if __name__ == '__main__':
    app.run(debug=True, port=5000)
"@
    $appTemplate | Out-File -FilePath (Join-Path $Name 'app.py') -Encoding utf8
    
    $reqTemplate = @"
Flask>=3.0.0
python-dotenv>=1.0.0
"@
    $reqTemplate | Out-File -FilePath (Join-Path $Name 'requirements.txt') -Encoding utf8
    
    New-Item -ItemType Directory -Path (Join-Path $Name 'templates') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $Name 'static') -Force | Out-Null
    
    Write-Host "Projeto Flask [$Name] criado com sucesso!" -ForegroundColor Green
}

function fastapi-new {
    [CmdletBinding(SupportsShouldProcess)]
    param([string]$Name, [switch]$Force)
    if (-not $Name) {
        $Name = Read-Host 'Nome do projeto FastAPI'
    }
    if (-not $Name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    
    if ((Test-Path -LiteralPath $Name) -and (Get-ChildItem -LiteralPath $Name -Force -ErrorAction SilentlyContinue) -and -not $Force) {
        Write-Host "Destino [$Name] ja existe e nao esta vazio. Use -Force para atualizar os arquivos gerados." -ForegroundColor Red
        return
    }
    if (-not $PSCmdlet.ShouldProcess($Name, 'Criar estrutura FastAPI')) { return }
    New-Item -ItemType Directory -Path $Name -Force | Out-Null
    
    $mainTemplate = @"
import os

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title='$Name', version='1.0.0')

allowed_origins = [
    origin.strip()
    for origin in os.getenv('CORS_ORIGINS', 'http://localhost:3000').split(',')
    if origin.strip()
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=True,
    allow_methods=['*'],
    allow_headers=['*'],
)

@app.get('/')
async def root():
    return {'message': 'Hello, FastAPI!', 'status': 'ok'}

@app.get('/health')
async def health():
    return {'status': 'healthy'}
"@
    $mainTemplate | Out-File -FilePath (Join-Path $Name 'main.py') -Encoding utf8
    
    $reqTemplate = @"
fastapi>=0.110.0
uvicorn[standard]>=0.28.0
python-dotenv>=1.0.0
pydantic>=2.6.0
"@
    $reqTemplate | Out-File -FilePath (Join-Path $Name 'requirements.txt') -Encoding utf8
    
    New-Item -ItemType Directory -Path (Join-Path $Name 'app\routers') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $Name 'app\models') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $Name 'app\schemas') -Force | Out-Null
    New-Item -ItemType File -Path (Join-Path $Name 'app\__init__.py') -Force | Out-Null
    
    Write-Host "Projeto FastAPI [$Name] criado com sucesso!" -ForegroundColor Green
    Write-Host "  Execute: cd $Name; uvicorn main:app --reload" -ForegroundColor Yellow
}

function api-test {
    param([string]$Url, [string]$Method = 'GET', [string]$Body)
    if (-not $Url) {
        $Url = Read-Host 'URL da API'
    }
    if (-not $Url) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    if (-not $Method) { $Method = 'GET' }
    
    Write-Host "Testando $Method $Url..." -ForegroundColor Cyan
    try {
        $params = @{
            Uri = $Url
            Method = $Method
            UseBasicParsing = $true
        }
        if ($Body) {
            $params['Body'] = $Body
            $params['ContentType'] = 'application/json'
        }
        
        $response = Invoke-WebRequest @params
        Write-Host "Status: $($response.StatusCode) $($response.StatusDescription)" -ForegroundColor Green
        Write-Host 'Response:' -ForegroundColor White
        try {
            $json = $response.Content | ConvertFrom-Json
            $json | ConvertTo-Json -Depth 10
        } catch {
            $response.Content
        }
    } catch {
        Write-Host ("Erro: " + $_.Exception.Message) -ForegroundColor Red
    }
}

# ============================================================
#  DATA SCIENCE
# ============================================================

function jup {
    Enable-Venv | Out-Null
    Write-Host 'Iniciando Jupyter...' -ForegroundColor Cyan
    if (Get-Command jupyter -ErrorAction SilentlyContinue) {
        jupyter notebook
    } else {
        Write-Host 'Jupyter nao encontrado. Instalando no ambiente...' -ForegroundColor Yellow
        pip install jupyter
        jupyter notebook
    }
}

function nb-new {
    [CmdletBinding(SupportsShouldProcess)]
    param([string]$Name, [switch]$Force)
    if (-not $Name) {
        $Name = Read-Host 'Nome do notebook (sem .ipynb)'
    }
    if (-not $Name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    $cleanName = $Name -replace '\.ipynb$', ''
    $targetFile = "$cleanName.ipynb"
    if ((Test-Path -LiteralPath $targetFile) -and -not $Force) {
        Write-Host "$targetFile ja existe. Use -Force para sobrescrever." -ForegroundColor Red
        return
    }
    if (-not $PSCmdlet.ShouldProcess($targetFile, 'Criar notebook Jupyter')) { return }
    $nbTemplate = @"
{
 "cells": [
  {
   "cell_type": "markdown",
   "metadata": {},
   "source": [
    "# $cleanName\n",
    "\n",
    "Analise exploratoria de dados"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "import pandas as pd\n",
    "import numpy as np\n",
    "import matplotlib.pyplot as plt\n",
    "import seaborn as sns\n",
    "\n",
    "plt.style.use('seaborn-v0_8')\n",
    "pd.set_option('display.max_columns', None)\n",
    "pd.set_option('display.max_rows', 100)\n",
    "\n",
    "%matplotlib inline"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "# Carregar dados\n",
    "# df = pd.read_csv('data.csv')\n",
    "# df.head()"
   ]
  }
 ],
 "metadata": {
  "kernelspec": {
   "display_name": "Python 3",
   "language": "python",
   "name": "python3"
  },
  "language_info": {
   "name": "python",
   "version": "3.11.0"
  }
 },
 "nbformat": 4,
 "nbformat_minor": 4
}
"@
    $nbTemplate | Out-File -FilePath $targetFile -Encoding utf8
    Write-Host "Notebook [$targetFile] criado com sucesso!" -ForegroundColor Green
}

function csv-view {
    param([string]$File, [int]$Rows = 10)
    if (-not $File) {
        $File = Read-Host 'Caminho do arquivo CSV'
    }
    if (-not $File -or -not (Test-Path $File)) {
        Write-Host 'Arquivo nao encontrado' -ForegroundColor Red
        return
    }
    Write-Host "Visualizando $File ($Rows linhas)..." -ForegroundColor Cyan
    
    # Se pandas estiver disponivel, usa Python passando argumento seguro via sys.argv (imune a escape de barras no Windows)
    $hasPython = Get-Command python -ErrorAction SilentlyContinue
    if ($hasPython) {
        python -c "import sys, pandas as pd; df = pd.read_csv(sys.argv[1]); print(df.head(int(sys.argv[2])).to_string())" (Resolve-Path $File).Path $Rows
    } else {
        # Fallback nativo do PowerShell
        Import-Csv -Path $File | Select-Object -First $Rows | Format-Table -AutoSize
    }
}

function data-check {
    param([string]$File)
    if (-not $File) {
        $File = Read-Host 'Caminho do arquivo CSV'
    }
    if (-not $File -or -not (Test-Path $File)) {
        Write-Host 'Arquivo nao encontrado' -ForegroundColor Red
        return
    }
    Write-Host "Analisando $File..." -ForegroundColor Cyan
    python -c "import sys, pandas as pd; df = pd.read_csv(sys.argv[1]); print('Shape:', df.shape); print('\nTipos de Colunas:\n', df.dtypes); print('\nValores Nulos:\n', df.isnull().sum()); print('\nEstatisticas Descritivas:\n', df.describe())" (Resolve-Path $File).Path
}

# ============================================================
#  AUTOMACAO
# ============================================================

function script-new {
    [CmdletBinding(SupportsShouldProcess)]
    param([string]$Name, [switch]$Force)
    if (-not $Name) {
        $Name = Read-Host 'Nome do script (sem .py)'
    }
    if (-not $Name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    $cleanName = $Name -replace '\.py$', ''
    $targetFile = "$cleanName.py"
    if ((Test-Path -LiteralPath $targetFile) -and -not $Force) {
        Write-Host "$targetFile ja existe. Use -Force para sobrescrever." -ForegroundColor Red
        return
    }
    if (-not $PSCmdlet.ShouldProcess($targetFile, 'Criar script Python')) { return }
    $scriptTemplate = @"
#!/usr/bin/env python3
# -*- coding: utf-8 -*-
'''
$cleanName
Descricao: Script de automacao
Data: $(Get-Date -Format 'yyyy-MM-dd')
'''

import sys
import argparse
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description='$cleanName')
    parser.add_argument('--input', '-i', help='Arquivo de entrada')
    parser.add_argument('--output', '-o', help='Arquivo de saida')
    args = parser.parse_args()
    
    print('Iniciando $cleanName...')
    # Seu codigo aqui
    print('Concluido com sucesso!')


if __name__ == '__main__':
    try:
        main()
    except KeyboardInterrupt:
        print('\nInterrompido pelo usuario')
        sys.exit(1)
    except Exception as e:
        print(f'Erro: {e}')
        sys.exit(1)
"@
    $scriptTemplate | Out-File -FilePath $targetFile -Encoding utf8
    Write-Host "Script [$targetFile] criado com sucesso!" -ForegroundColor Green
}

function py-run {
    param([string]$File, [string[]]$ScriptArgs)
    if (-not $File) {
        $File = Read-Host 'Nome do script Python'
    }
    if (-not $File) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    if (-not (Test-Path $File)) {
        Write-Host 'Arquivo nao encontrado' -ForegroundColor Red
        return
    }
    Write-Host "Executando $File..." -ForegroundColor Cyan
    try {
        if ($ScriptArgs) {
            python $File @ScriptArgs
        } else {
            python $File
        }
    } catch {
        Write-Host ("Erro ao executar: " + $_.Exception.Message) -ForegroundColor Red
    }
}

function py-lint {
    param([string]$Path = '.')
    Write-Host "Executando linting em $Path..." -ForegroundColor Cyan
    Enable-Venv | Out-Null
    
    $linted = $false
    
    # 1. Ruff (ultra-rapido e moderno)
    if (Get-Command ruff -ErrorAction SilentlyContinue) {
        Write-Host 'Ruff (check & format):' -ForegroundColor Yellow
        ruff check $Path
        ruff format --check $Path
        $linted = $true
    }
    
    # 2. Flake8
    if (Get-Command flake8 -ErrorAction SilentlyContinue) {
        Write-Host 'flake8:' -ForegroundColor Yellow
        flake8 $Path --max-line-length=120 '--exclude=venv,.venv,env'
        $linted = $true
    }
    
    # 3. Black
    if (Get-Command black -ErrorAction SilentlyContinue) {
        Write-Host 'black (check):' -ForegroundColor Yellow
        black --check $Path --exclude='(venv|\.venv|env)'
        $linted = $true
    }
    
    # 4. isort
    if (Get-Command isort -ErrorAction SilentlyContinue) {
        Write-Host 'isort (check):' -ForegroundColor Yellow
        isort --check-only $Path --skip venv --skip .venv --skip env
        $linted = $true
    }
    
    # 5. Mypy
    if (Get-Command mypy -ErrorAction SilentlyContinue) {
        Write-Host 'mypy (type checking):' -ForegroundColor Yellow
        mypy $Path --ignore-missing-imports
        $linted = $true
    }
    
    if (-not $linted) {
        Write-Host 'Nenhum linter encontrado. Instalando ruff (recomendado)...' -ForegroundColor Yellow
        pip install ruff
        Write-Host 'Ruff instalado! Execute py-lint novamente' -ForegroundColor Green
    }
}

# ============================================================
#  MACHINE LEARNING
# ============================================================

function ml-env {
    param([string]$Preset)
    Write-Host ''
    Write-Host '  Configurador de Ambiente de Machine Learning' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    
    Enable-Venv | Out-Null
    if (-not (Get-VenvPath)) {
        Write-Host 'Criando virtualenv (.venv)...' -ForegroundColor Cyan
        pyvenv .venv
    }
    
    if (-not $Preset) {
        Write-Host '  Escolha o perfil de instalacao:' -ForegroundColor Yellow
        Write-Host '  [1] Core ML (numpy, pandas, scikit-learn, matplotlib, seaborn, jupyter)' -ForegroundColor White
        Write-Host '  [2] PyTorch + Core ML' -ForegroundColor White
        Write-Host '  [3] TensorFlow + Core ML' -ForegroundColor White
        Write-Host '  [4] Full (Todos os frameworks)' -ForegroundColor White
        Write-Host ''
        $Preset = Read-Host '  Opcao [1]'
    }
    
    $coreLibs = @('numpy', 'pandas', 'scikit-learn', 'matplotlib', 'seaborn', 'jupyter')
    
    $packages = switch ($Preset) {
        '2' {
            Write-Host 'Instalando Core ML + PyTorch...' -ForegroundColor Cyan
            $coreLibs + @('torch', 'torchvision')
        }
        '3' {
            Write-Host 'Instalando Core ML + TensorFlow...' -ForegroundColor Cyan
            $coreLibs + @('tensorflow')
        }
        '4' {
            Write-Host 'Instalando ambiente completo...' -ForegroundColor Cyan
            $coreLibs + @('torch', 'torchvision', 'tensorflow')
        }
        default {
            Write-Host 'Instalando Core ML...' -ForegroundColor Cyan
            $coreLibs
        }
    }

    try {
        Invoke-DevExternal -Command 'pip' -Arguments (@('install') + $packages)
        Write-Host 'Ambiente de Machine Learning configurado com sucesso!' -ForegroundColor Green
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

function ml-notebook {
    [CmdletBinding(SupportsShouldProcess)]
    param([string]$Name, [switch]$Force)
    if (-not $Name) {
        $Name = Read-Host 'Nome do notebook ML (sem .ipynb)'
    }
    if (-not $Name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    $cleanName = $Name -replace '\.ipynb$', ''
    $targetFile = "$cleanName.ipynb"
    if ((Test-Path -LiteralPath $targetFile) -and -not $Force) {
        Write-Host "$targetFile ja existe. Use -Force para sobrescrever." -ForegroundColor Red
        return
    }
    if (-not $PSCmdlet.ShouldProcess($targetFile, 'Criar notebook de Machine Learning')) { return }
    $nbTemplate = @"
{
 "cells": [
  {
   "cell_type": "markdown",
   "metadata": {},
   "source": [
    "# $cleanName\n",
    "\n",
    "Pipeline de Machine Learning"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "import numpy as np\n",
    "import pandas as pd\n",
    "import matplotlib.pyplot as plt\n",
    "import seaborn as sns\n",
    "from sklearn.model_selection import train_test_split, cross_val_score\n",
    "from sklearn.preprocessing import StandardScaler\n",
    "from sklearn.metrics import accuracy_score, classification_report, confusion_matrix\n",
    "\n",
    "plt.style.use('seaborn-v0_8')\n",
    "pd.set_option('display.max_columns', None)\n",
    "\n",
    "%matplotlib inline"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "# Carregar dados\n",
    "# df = pd.read_csv('data.csv')\n",
    "# df.head()"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "# Divisao de treino e teste\n",
    "# X = df.drop('target', axis=1)\n",
    "# y = df['target']\n",
    "# X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "# Treinamento e Avaliacao\n",
    "# from sklearn.ensemble import RandomForestClassifier\n",
    "# model = RandomForestClassifier()\n",
    "# model.fit(X_train, y_train)\n",
    "# y_pred = model.predict(X_test)\n",
    "# print(classification_report(y_test, y_pred))"
   ]
  }
 ],
 "metadata": {
  "kernelspec": {
   "display_name": "Python 3",
   "language": "python",
   "name": "python3"
  },
  "language_info": {
   "name": "python",
   "version": "3.11.0"
  }
 },
 "nbformat": 4,
 "nbformat_minor": 4
}
"@
    $nbTemplate | Out-File -FilePath $targetFile -Encoding utf8
    Write-Host "Notebook ML [$targetFile] criado com sucesso!" -ForegroundColor Green
}

# ============================================================
#  DEVOPS
# ============================================================

function req-gen {
    Enable-Venv | Out-Null
    if (-not (Get-VenvPath) -and -not $env:VIRTUAL_ENV) {
        Write-Host 'Aviso: Nenhum virtualenv ativo. requirements.txt pode incluir pacotes globais.' -ForegroundColor Yellow
    }
    Write-Host 'Gerando requirements.txt...' -ForegroundColor Cyan
    try {
        $requirements = Invoke-DevExternal -Command 'pip' -Arguments @('freeze')
        $requirements | Out-File -FilePath 'requirements.txt' -Encoding utf8
        Write-Host 'requirements.txt gerado com sucesso!' -ForegroundColor Green
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

function req-freeze {
    Enable-Venv | Out-Null
    Write-Host 'Congelando dependencias estritas em requirements.txt...' -ForegroundColor Cyan
    try {
        $requirements = Invoke-DevExternal -Command 'pip' -Arguments @('freeze')
        $requirements | Out-File -FilePath 'requirements.txt' -Encoding utf8
        Write-Host 'Dependencias congeladas com sucesso!' -ForegroundColor Green
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

function deploy-check {
    [CmdletBinding()]
    param([switch]$PassThru)

    Write-Host ''
    Write-Host '  Auditoria de Projeto para Deploy' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    $issues = @()
    $warnings = @()
    
    # 1. Checagem do .env
    if (-not (Test-Path '.env')) {
        $warnings += 'Arquivo .env nao encontrado (necessario configurar variaveis no servidor)'
    } else {
        # Verificar se .env esta no .gitignore
        if (Test-Path '.gitignore') {
            if (Test-GitRepo) {
                git check-ignore --quiet --no-index .env 2>$null
                $envIsIgnored = ($LASTEXITCODE -eq 0)
            } else {
                $gitignoreContent = Get-Content '.gitignore' -Raw
                $envIsIgnored = ($gitignoreContent -match '(^|\r?\n)\s*\.env(\s|$|\*)')
            }
            if (-not $envIsIgnored) {
                $issues += 'PERIGO: O arquivo .env NAO esta listado no .gitignore! Risco de vazamento de credenciais.'
            }
        } else {
            $issues += 'PERIGO: Nenhum .gitignore encontrado no projeto.'
        }
        
        # Verificar flag de DEBUG
        $debugVal = Get-EnvVar "APP_DEBUG"
        if ($debugVal -match '^(?i:true|1|yes|on)$') {
            $warnings += 'APP_DEBUG esta definido como true no .env'
        }
    }
    
    # 2. Checagem de Django
    if (Test-Path 'manage.py') {
        python manage.py makemigrations --check --dry-run *> $null
        if ($LASTEXITCODE -ne 0) {
            $issues += 'Existem alteracoes de modelos Django sem migrations criadas, ou a verificacao falhou.'
        }
        $migrations = python manage.py showmigrations 2>&1
        if ($LASTEXITCODE -ne 0) {
            $issues += 'Nao foi possivel verificar o estado das migrations do Django.'
        } elseif ($migrations -match '\[ \]') {
            $issues += 'Existem migrations do Django pendentes de aplicacao.'
        }
    }
    
    # 3. Checagem de Dependencias
    if (-not (Test-Path 'requirements.txt') -and -not (Test-Path 'package.json') -and -not (Test-Path 'pyproject.toml') -and -not (Test-Path 'uv.lock')) {
        $issues += 'Nenhum manifesto de dependencias (requirements.txt, package.json, etc.) encontrado.'
    }
    
    # 4. Checagem Git
    if (Test-GitRepo) {
        $uncommitted = git status --porcelain 2>$null
        if ($uncommitted) {
            $warnings += 'Existem arquivos modificados/nao commitados no Git.'
        }
    } else {
        $warnings += 'O diretorio nao esta versionado com Git.'
    }
    
    # Relatorio
    if ($issues.Count -eq 0 -and $warnings.Count -eq 0) {
        Write-Host '  [OK] Projeto 100% pronto para deploy!' -ForegroundColor Green
    } else {
        if ($issues.Count -gt 0) {
            Write-Host '  [ERROS CRITICOS]:' -ForegroundColor Red
            foreach ($iss in $issues) {
                Write-Host ('    - ' + $iss) -ForegroundColor Red
            }
        }
        if ($warnings.Count -gt 0) {
            Write-Host '  [AVISOS]:' -ForegroundColor Yellow
            foreach ($w in $warnings) {
                Write-Host ('    - ' + $w) -ForegroundColor Yellow
            }
        }
    }
    Write-Host ''

    $report = [pscustomobject]@{
        IsReady = ($issues.Count -eq 0)
        Issues = @($issues)
        Warnings = @($warnings)
    }
    if ($PassThru) { return $report }
}

function gh-init {
    param([string]$RemoteUrl)
    Write-Host 'Inicializando repositorio Git...' -ForegroundColor Cyan
    if (-not (Test-GitRepo)) {
        git init
        git branch -M main 2>$null
    }
    
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        Write-Host 'GitHub CLI (gh) detectado!' -ForegroundColor Green
        $createGh = Read-Host 'Deseja criar repositorio remoto no GitHub via gh? [s/N]'
        if ($createGh -eq 's' -or $createGh -eq 'S') {
            gh repo create
            return
        }
    }
    
    if (-not $RemoteUrl) {
        $RemoteUrl = Read-Host 'URL do repositorio remoto origin (Enter para pular)'
    }
    if ($RemoteUrl) {
        git remote add origin $RemoteUrl 2>$null
        if ($LASTEXITCODE -ne 0) {
            git remote set-url origin $RemoteUrl
        }
        Write-Host "Remote origin definido para: $RemoteUrl" -ForegroundColor Green
    }
}

# ============================================================
#  ESTUDO
# ============================================================

function study-new {
    [CmdletBinding(SupportsShouldProcess)]
    param([string]$Name, [switch]$Force)
    if (-not $Name) {
        $Name = Read-Host 'Nome da pasta de estudo'
    }
    if (-not $Name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    
    if ((Test-Path -LiteralPath $Name) -and (Get-ChildItem -LiteralPath $Name -Force -ErrorAction SilentlyContinue) -and -not $Force) {
        Write-Host "Destino [$Name] ja existe e nao esta vazio. Use -Force para atualizar os arquivos gerados." -ForegroundColor Red
        return
    }
    if (-not $PSCmdlet.ShouldProcess($Name, 'Criar estrutura de estudos')) { return }

    New-Item -ItemType Directory -Path (Join-Path $Name 'notebooks') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $Name 'data') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $Name 'scripts') -Force | Out-Null
    
    $readmeTemplate = @"
# $Name

## Descricao
Projeto de estudo sobre: $Name

## Objetivos
- [ ] Conceitos Fundamentais
- [ ] Exercicios Praticos
- [ ] Mini-projeto

## Recursos
- [Documentacao Oficial](https://docs.python.org/3/)
"@
    $readmeTemplate | Out-File -FilePath (Join-Path $Name 'README.md') -Encoding utf8
    Write-Host "Pasta de estudo [$Name] criada com sucesso!" -ForegroundColor Green
}

function py-version {
    Write-Host ''
    Write-Host '  Informacoes do Ambiente Python' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    
    $activeVenv = Get-VenvPath
    if ($activeVenv) {
        Write-Host "  Virtualenv Ativo: $activeVenv" -ForegroundColor Green
    } else {
        Write-Host '  Virtualenv:      Nenhum (usando ambiente global)' -ForegroundColor Yellow
    }
    
    Write-Host '  Versao Python:   ' -ForegroundColor White -NoNewline
    python --version
    Write-Host '  Versao Pip:      ' -ForegroundColor White -NoNewline
    pip --version
    Write-Host ''
    Write-Host '  Pacotes instalados (primeiros 15):' -ForegroundColor Cyan
    pip list | Select-Object -First 17
    Write-Host ''
}

function py-upgrade {
    Write-Host 'Atualizando pip, setuptools e wheel...' -ForegroundColor Cyan
    Enable-Venv | Out-Null
    try {
        Invoke-DevExternal -Command 'python' -Arguments @('-m', 'pip', 'install', '--upgrade', 'pip', 'setuptools', 'wheel')
        Write-Host 'Pacotes base atualizados com sucesso!' -ForegroundColor Green
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

function doc-search {
    param([string]$Term)
    if (-not $Term) {
        $Term = Read-Host 'Termo para buscar na documentacao Python'
    }
    if (-not $Term) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    Write-Host "Buscando documentacao para: $Term..." -ForegroundColor Cyan
    python -c "import sys, pydoc; pydoc.help(sys.argv[1])" $Term
}

# ============================================================
#  UTILITARIOS (NATIVOS E RAPIDOS)
# ============================================================

function py-calc {
    [CmdletBinding()]
    param([string]$Expr)
    if (-not $Expr) {
        $Expr = Read-Host 'Expressao matematica (ex: 2**10 + 24 ou 50 * 3.5)'
    }
    if (-not $Expr) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    
    if ($Expr.Length -gt 500) {
        Write-Host 'Expressao muito longa (maximo: 500 caracteres)' -ForegroundColor Red
        return
    }

    $hasPython = Get-Command python -ErrorAction SilentlyContinue
    if (-not $hasPython) {
        Write-Host 'Python nao encontrado no PATH' -ForegroundColor Red
        return
    }

    # O parser AST aceita apenas numeros, operadores matematicos e funcoes explicitamente permitidas.
    $pythonCode = @'
import ast
import math
import operator
import sys

BIN_OPS = {
    ast.Add: operator.add,
    ast.Sub: operator.sub,
    ast.Mult: operator.mul,
    ast.Div: operator.truediv,
    ast.FloorDiv: operator.floordiv,
    ast.Mod: operator.mod,
    ast.Pow: operator.pow,
}
UNARY_OPS = {ast.UAdd: operator.pos, ast.USub: operator.neg}
FUNCTIONS = {
    "abs": abs,
    "round": round,
    "min": min,
    "max": max,
    "sqrt": math.sqrt,
    "sin": math.sin,
    "cos": math.cos,
    "tan": math.tan,
    "log": math.log,
    "log10": math.log10,
    "exp": math.exp,
}
CONSTANTS = {"pi": math.pi, "e": math.e, "tau": math.tau}

def calculate(node):
    if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
        return node.value
    if isinstance(node, ast.BinOp) and type(node.op) in BIN_OPS:
        left = calculate(node.left)
        right = calculate(node.right)
        if isinstance(node.op, ast.Pow) and abs(right) > 10000:
            raise ValueError("expoente fora do limite")
        return BIN_OPS[type(node.op)](left, right)
    if isinstance(node, ast.UnaryOp) and type(node.op) in UNARY_OPS:
        return UNARY_OPS[type(node.op)](calculate(node.operand))
    if isinstance(node, ast.Name) and node.id in CONSTANTS:
        return CONSTANTS[node.id]
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id in FUNCTIONS and not node.keywords:
        return FUNCTIONS[node.func.id](*(calculate(arg) for arg in node.args))
    raise ValueError("elemento nao permitido")

expression = sys.argv[1].replace("^", "**")
print(calculate(ast.parse(expression, mode="eval").body))
'@

    # Base64 evita que o Windows PowerShell 5.1 remova aspas internas ao montar a linha nativa.
    $encodedCode = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($pythonCode))
    $bootstrap = "import base64;exec(base64.b64decode('$encodedCode'))"
    $result = python -c $bootstrap $Expr 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Verbose ($result -join [Environment]::NewLine)
        Write-Host 'Expressao invalida ou nao permitida' -ForegroundColor Red
        return
    }
    Write-Host "Resultado: $result" -ForegroundColor Green
}

function py-json {
    param([string]$InputOrFile)
    if (-not $InputOrFile) {
        $InputOrFile = Read-Host 'JSON ou caminho do arquivo .json'
    }
    if (-not $InputOrFile) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    try {
        if (Test-Path $InputOrFile) {
            $content = Get-Content $InputOrFile -Raw
            $obj = $content | ConvertFrom-Json
            $obj | ConvertTo-Json -Depth 20
        } else {
            $obj = $InputOrFile | ConvertFrom-Json
            $obj | ConvertTo-Json -Depth 20
        }
    } catch {
        Write-Host ("Erro ao formatar JSON: " + $_.Exception.Message) -ForegroundColor Red
    }
}

function py-encode {
    param([string]$Text, [string]$Type)
    if (-not $Text) {
        Write-Host ''
        Write-Host '  Opcoes de codificacao:' -ForegroundColor Cyan
        Write-Host '  [1] Base64 Encode' -ForegroundColor White
        Write-Host '  [2] Base64 Decode' -ForegroundColor White
        Write-Host '  [3] URL Encode' -ForegroundColor White
        Write-Host '  [4] URL Decode' -ForegroundColor White
        Write-Host ''
        $Type = Read-Host '  Escolha [1]'
        $Text = Read-Host '  Texto'
    }
    if (-not $Text) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    
    try {
        switch ($Type) {
            '2' {
                $bytes = [System.Convert]::FromBase64String($Text)
                $decoded = [System.Text.Encoding]::UTF8.GetString($bytes)
                Write-Host "Decodificado (Base64): $decoded" -ForegroundColor Green
            }
            '3' {
                $encoded = [System.Uri]::EscapeDataString($Text)
                Write-Host "Codificado (URL): $encoded" -ForegroundColor Green
            }
            '4' {
                $decoded = [System.Uri]::UnescapeDataString($Text)
                Write-Host "Decodificado (URL): $decoded" -ForegroundColor Green
            }
            default {
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
                $encoded = [System.Convert]::ToBase64String($bytes)
                Write-Host "Codificado (Base64): $encoded" -ForegroundColor Green
            }
        }
    } catch {
        Write-Host ("Erro ao processar: " + $_.Exception.Message) -ForegroundColor Red
    }
}

function py-hash {
    param(
        [string]$InputOrFile,
        [ValidateSet('ALL', 'SHA256', 'MD5', 'SHA1')] [string]$Algorithm = 'ALL'
    )
    if (-not $InputOrFile) {
        $InputOrFile = Read-Host 'Texto ou caminho do arquivo'
    }
    if (-not $InputOrFile) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    
    $algorithms = if ($Algorithm -eq 'ALL') { @('MD5', 'SHA256') } else { @($Algorithm) }
    Write-Host ''
    Write-Host '  Hashes:' -ForegroundColor Cyan
    if (Test-Path $InputOrFile) {
        Write-Host "  Arquivo: $InputOrFile" -ForegroundColor White
        foreach ($algorithmName in $algorithms) {
            $hash = (Get-FileHash -Path $InputOrFile -Algorithm $algorithmName).Hash
            Write-Host ("  {0,-7} {1}" -f ($algorithmName + ':'), $hash) -ForegroundColor Green
        }
    } else {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($InputOrFile)
        Write-Host "  Texto:   $InputOrFile" -ForegroundColor White
        foreach ($algorithmName in $algorithms) {
            $hashObject = switch ($algorithmName) {
                'MD5' { [System.Security.Cryptography.MD5]::Create() }
                'SHA1' { [System.Security.Cryptography.SHA1]::Create() }
                default { [System.Security.Cryptography.SHA256]::Create() }
            }
            try {
                $hash = [System.BitConverter]::ToString($hashObject.ComputeHash($bytes)) -replace '-'
                Write-Host ("  {0,-7} {1}" -f ($algorithmName + ':'), $hash) -ForegroundColor Green
            } finally {
                if ($hashObject) { $hashObject.Dispose() }
            }
        }
    }
    Write-Host ''
}

# ============================================================
#  ALIAS PRINCIPAL
# ============================================================

function dev-run {
    param([Parameter(ValueFromRemainingArguments = $true)] [string[]]$Arguments = @())
    Invoke-ProjectAction -Action 'run' -Arguments $Arguments
}

function dev-test {
    param([Parameter(ValueFromRemainingArguments = $true)] [string[]]$Arguments = @())
    Invoke-ProjectAction -Action 'test' -Arguments $Arguments
}

function dev-lint {
    param([Parameter(ValueFromRemainingArguments = $true)] [string[]]$Arguments = @())
    Invoke-ProjectAction -Action 'lint' -Arguments $Arguments
}

function dev-format {
    param([Parameter(ValueFromRemainingArguments = $true)] [string[]]$Arguments = @())
    Invoke-ProjectAction -Action 'format' -Arguments $Arguments
}

function dev-doctor {
    [CmdletBinding()]
    param([switch]$PassThru)

    $checks = [System.Collections.Generic.List[object]]::new()
    $powerShellStatus = if ($PSVersionTable.PSVersion -ge [version]'5.1') { 'OK' } else { 'FAIL' }
    $checks.Add([pscustomobject]@{
            Name = 'PowerShell'
            Status = $powerShellStatus
            Detail = $PSVersionTable.PSVersion.ToString()
        })

    $checks.Add((Test-DevCommand -Name 'git' -VersionArguments @('--version') -DisplayName 'Git'))
    $dockerCheck = Test-DevCommand -Name 'docker' -VersionArguments @('--version') -DisplayName 'Docker CLI'
    $checks.Add($dockerCheck)
    if ($dockerCheck.Status -eq 'OK') {
        try {
            $dockerInfo = @(& docker info --format '{{.ServerVersion}}' 2>&1)
            if ($LASTEXITCODE -eq 0) {
                $checks.Add([pscustomobject]@{ Name = 'Docker daemon'; Status = 'OK'; Detail = "Servidor $($dockerInfo[0])" })
            } else {
                $checks.Add([pscustomobject]@{ Name = 'Docker daemon'; Status = 'WARN'; Detail = 'Indisponivel ou sem permissao' })
            }
        } catch {
            $checks.Add([pscustomobject]@{ Name = 'Docker daemon'; Status = 'WARN'; Detail = 'Indisponivel ou sem permissao' })
        }
    }
    $checks.Add((Test-DevCommand -Name 'python' -VersionArguments @('--version') -DisplayName 'Python'))
    $checks.Add((Test-DevCommand -Name 'node' -VersionArguments @('--version') -DisplayName 'Node.js'))
    $checks.Add((Test-DevCommand -Name 'uv' -VersionArguments @('--version') -DisplayName 'uv'))

    if (Get-Command git -ErrorAction SilentlyContinue) {
        if (Test-GitRepo) {
            $branch = Get-CurrentBranch
            if (-not $branch) { $branch = 'HEAD destacado' }
            $checks.Add([pscustomobject]@{ Name = 'Repositorio Git'; Status = 'OK'; Detail = "Repositorio valido ($branch)" })
        } else {
            $checks.Add([pscustomobject]@{ Name = 'Repositorio Git'; Status = 'WARN'; Detail = 'Diretorio atual nao pertence a um repositorio' })
        }
    }

    $checks.Add((Get-DevVenvDiagnostic))
    $checks.Add((Get-DevPathDiagnostic))
    $writable = Test-CurrentDirectoryWritable
    $checks.Add([pscustomobject]@{
            Name = 'Permissao de escrita'
            Status = $(if ($writable) { 'OK' } else { 'FAIL' })
            Detail = $(if ($writable) { "Diretorio gravavel: $(Get-Location)" } else { "Sem permissao de escrita: $(Get-Location)" })
        })

    $result = [pscustomobject]@{
        IsHealthy = @($checks | Where-Object Status -eq 'FAIL').Count -eq 0
        Checks = @($checks)
        WarningCount = @($checks | Where-Object Status -eq 'WARN').Count
        FailureCount = @($checks | Where-Object Status -eq 'FAIL').Count
    }

    Write-Host ''
    Write-Host '  Diagnostico do ambiente' -ForegroundColor Cyan
    $checks | Format-Table Name, Status, Detail -AutoSize | Out-Host
    $summaryColor = if ($result.IsHealthy) { 'Green' } else { 'Red' }
    Write-Host ("  Resultado: {0} falhas, {1} avisos" -f $result.FailureCount, $result.WarningCount) -ForegroundColor $summaryColor
    Write-Host ''

    if ($PassThru) { return $result }
}

function devhelp {
    param([string]$Group)
    Show-DevHelp -Group $Group
}

$publicFunctions = @(
    'devhelp',
    'gs', 'ga', 'gcom', 'gpush', 'gpull', 'glog', 'gb', 'gco', 'gdiff', 'gnew', 'ginit',
    'dps', 'dpsa', 'dimg', 'dup', 'ddown', 'drestart', 'dlogs', 'dexec', 'dclean', 'dinit',
    'env-new', 'env-edit', 'env-show', 'env-copy', 'env-check',
    'serve', 'deps', 'mkproj', 'pyvenv', 'port', 'dev-doctor', 'dev-run', 'dev-test', 'dev-lint', 'dev-format',
    'myip', 'flush-dns', 'sysinfo', 'recycle', 'path-edit',
    'dj-start', 'dj-app', 'flask-new', 'fastapi-new', 'api-test',
    'jup', 'nb-new', 'csv-view', 'data-check',
    'script-new', 'py-run', 'py-lint',
    'ml-env', 'ml-notebook',
    'req-gen', 'req-freeze', 'deploy-check', 'gh-init',
    'study-new', 'py-version', 'py-upgrade', 'doc-search',
    'py-calc', 'py-json', 'py-encode', 'py-hash'
)

Export-ModuleMember -Function $publicFunctions
