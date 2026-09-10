#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$InstallRoot = (Join-Path $env:USERPROFILE '.devshortcuts'),
    [string[]]$ProfilePaths
)

<#
.SYNOPSIS
    Instalador do DevShortcuts.
.DESCRIPTION
    Copia o modulo para o diretorio do usuario e gerencia um bloco delimitado
    nos perfis do Windows PowerShell e do PowerShell 7+.
#>

$ErrorActionPreference = 'Stop'
$installDir = $InstallRoot
$moduleSource = Join-Path $PSScriptRoot 'DevShortcuts'
$moduleTarget = Join-Path $installDir 'DevShortcuts'
$moduleManifest = Join-Path $moduleTarget 'DevShortcuts.psd1'
$blockStart = '# >>> DevShortcuts >>>'
$blockEnd = '# <<< DevShortcuts <<<'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmssfff'
$profileBackups = @{}
$requestedProfilePaths = $ProfilePaths

function Get-TargetProfiles {
    if ($requestedProfilePaths) { return @($requestedProfilePaths | Select-Object -Unique) }
    $profiles = @($PROFILE)
    $documents = [Environment]::GetFolderPath('MyDocuments')
    $candidates = @(
        (Join-Path $documents 'PowerShell\Microsoft.PowerShell_profile.ps1'),
        (Join-Path $documents 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1')
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and $profiles -notcontains $candidate) {
            $profiles += $candidate
        }
    }
    return @($profiles | Where-Object { $_ } | Select-Object -Unique)
}

function Invoke-ManagedProfileBlockUpdate {
    param([Parameter(Mandatory)] [string]$ProfilePath)

    $profileDirectory = Split-Path $ProfilePath -Parent
    if (-not (Test-Path -LiteralPath $profileDirectory)) {
        New-Item -ItemType Directory -Path $profileDirectory -Force | Out-Null
    }

    $existing = if (Test-Path -LiteralPath $ProfilePath) {
        [IO.File]::ReadAllText($ProfilePath)
    } else {
        ''
    }

    if (Test-Path -LiteralPath $ProfilePath) {
        $backupPath = "$ProfilePath.devshortcuts-$timestamp.bak"
        Copy-Item -LiteralPath $ProfilePath -Destination $backupPath -Force
        $profileBackups[$ProfilePath] = $backupPath
    } else {
        $profileBackups[$ProfilePath] = $null
    }

    $managedPattern = '(?ms)^\s*# >>> DevShortcuts >>>\r?\n.*?^# <<< DevShortcuts <<<\s*\r?\n?'
    $cleaned = [regex]::Replace($existing, $managedPattern, '').TrimEnd()

    # Migracao segura da entrada exata usada pelas versoes 2.1 e anteriores.
    $legacyScript = [regex]::Escape((Join-Path $installDir 'devshortcuts.ps1'))
    $legacyPattern = '(?im)^\s*\.\s+["'']?{0}["'']?\s*$\r?\n?' -f $legacyScript
    $cleaned = [regex]::Replace($cleaned, '(?im)^\s*# DevShortcuts\s*$\r?\n?', '')
    $cleaned = [regex]::Replace($cleaned, $legacyPattern, '').TrimEnd()

    $newline = [Environment]::NewLine
    $importLine = "Import-Module `"$moduleManifest`" -Force -DisableNameChecking"
    $managedBlock = "$blockStart$newline$importLine$newline$blockEnd"
    $newContent = if ($cleaned) { "$cleaned$newline$newline$managedBlock$newline" } else { "$managedBlock$newline" }
    [IO.File]::WriteAllText($ProfilePath, $newContent, (New-Object Text.UTF8Encoding($false)))
}

Write-Host ''
Write-Host '  ========================================' -ForegroundColor Cyan
Write-Host '  Instalador DevShortcuts v2.3' -ForegroundColor Cyan
Write-Host '  ========================================' -ForegroundColor Cyan
Write-Host ''

try {
    foreach ($requiredFile in @('DevShortcuts.psm1', 'DevShortcuts.psd1')) {
        if (-not (Test-Path -LiteralPath (Join-Path $moduleSource $requiredFile) -PathType Leaf)) {
            throw "$requiredFile nao encontrado em $moduleSource."
        }
    }

    if ($PSCmdlet.ShouldProcess($moduleTarget, 'Instalar modulo DevShortcuts')) {
        New-Item -ItemType Directory -Path $moduleTarget -Force | Out-Null
        Copy-Item -Path (Join-Path $moduleSource '*') -Destination $moduleTarget -Recurse -Force
    }

    foreach ($targetProfile in Get-TargetProfiles) {
        if ($PSCmdlet.ShouldProcess($targetProfile, 'Atualizar bloco gerenciado do perfil PowerShell')) {
            Invoke-ManagedProfileBlockUpdate -ProfilePath $targetProfile
            Write-Host "  Perfil configurado: $targetProfile" -ForegroundColor Green
        }
    }

    if ($WhatIfPreference) {
        Write-Host ''
        Write-Host '  Simulacao concluida; nenhuma alteracao foi aplicada.' -ForegroundColor Yellow
        return
    }

    $currentPolicy = Get-ExecutionPolicy -Scope CurrentUser
    $effectivePolicy = Get-ExecutionPolicy
    if ($currentPolicy -eq 'Restricted' -or ($currentPolicy -eq 'Undefined' -and $effectivePolicy -eq 'Restricted')) {
        Write-Host ''
        Write-Host '  AVISO: a ExecutionPolicy atual pode bloquear o modulo.' -ForegroundColor Yellow
        Write-Host '  Use RemoteSigned no escopo CurrentUser se a politica da organizacao permitir.' -ForegroundColor White
    }

    Write-Host ''
    Write-Host '  Instalacao concluida com sucesso.' -ForegroundColor Green
    Write-Host '  Reinicie o PowerShell ou execute: . $PROFILE' -ForegroundColor White
    Write-Host '  Teste com: devhelp' -ForegroundColor Yellow
    Write-Host ''
} catch {
    foreach ($entry in $profileBackups.GetEnumerator()) {
        if ($entry.Value -and (Test-Path -LiteralPath $entry.Value)) {
            Copy-Item -LiteralPath $entry.Value -Destination $entry.Key -Force
        } elseif (Test-Path -LiteralPath $entry.Key) {
            Remove-Item -LiteralPath $entry.Key -Force
        }
    }
    Write-Error "Instalacao cancelada e perfis restaurados: $($_.Exception.Message)"
    exit 1
}
