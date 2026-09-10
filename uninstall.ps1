#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [switch]$Force,
    [string]$InstallRoot = (Join-Path $env:USERPROFILE '.devshortcuts'),
    [string[]]$ProfilePaths
)

<#
.SYNOPSIS
    Desinstalador do DevShortcuts.
.DESCRIPTION
    Remove apenas o bloco gerenciado dos perfis e o diretorio de instalacao.
    Perfis alterados recebem backup antes da gravacao.
#>

$ErrorActionPreference = 'Stop'
$installDir = $InstallRoot
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmssfff'
$profileBackups = @{}
$requestedProfilePaths = $ProfilePaths

if ($Force -and -not $PSBoundParameters.ContainsKey('Confirm')) {
    $ConfirmPreference = 'None'
}

function Get-TargetProfiles {
    if ($requestedProfilePaths) { return @($requestedProfilePaths | Select-Object -Unique) }
    $profiles = @($PROFILE)
    $documents = [Environment]::GetFolderPath('MyDocuments')
    $profiles += Join-Path $documents 'PowerShell\Microsoft.PowerShell_profile.ps1'
    $profiles += Join-Path $documents 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1'
    return @($profiles | Where-Object { $_ } | Select-Object -Unique)
}

function Invoke-ManagedProfileBlockRemoval {
    param([Parameter(Mandatory)] [string]$ProfilePath)

    if (-not (Test-Path -LiteralPath $ProfilePath -PathType Leaf)) { return $false }
    $existing = [IO.File]::ReadAllText($ProfilePath)
    $managedPattern = '(?ms)^\s*# >>> DevShortcuts >>>\r?\n.*?^# <<< DevShortcuts <<<\s*\r?\n?'
    $cleaned = [regex]::Replace($existing, $managedPattern, '')

    # Tambem remove somente a entrada exata criada pelas versoes legadas.
    $legacyScript = [regex]::Escape((Join-Path $installDir 'devshortcuts.ps1'))
    $legacyPattern = '(?im)^\s*\.\s+["'']?{0}["'']?\s*$\r?\n?' -f $legacyScript
    $cleaned = [regex]::Replace($cleaned, '(?im)^\s*# DevShortcuts\s*$\r?\n?', '')
    $cleaned = [regex]::Replace($cleaned, $legacyPattern, '')

    if ($cleaned -eq $existing) { return $false }
    $backupPath = "$ProfilePath.devshortcuts-$timestamp.bak"
    Copy-Item -LiteralPath $ProfilePath -Destination $backupPath -Force
    $profileBackups[$ProfilePath] = $backupPath
    [IO.File]::WriteAllText($ProfilePath, $cleaned.TrimEnd() + [Environment]::NewLine, (New-Object Text.UTF8Encoding($false)))
    return $true
}

Write-Host ''
Write-Host '  ========================================' -ForegroundColor Cyan
Write-Host '  Desinstalador DevShortcuts' -ForegroundColor Cyan
Write-Host '  ========================================' -ForegroundColor Cyan
Write-Host ''

try {
    foreach ($profilePath in Get-TargetProfiles) {
        if ($PSCmdlet.ShouldProcess($profilePath, 'Remover bloco gerenciado do perfil PowerShell')) {
            if (Invoke-ManagedProfileBlockRemoval -ProfilePath $profilePath) {
                Write-Host "  Entrada removida do perfil: $profilePath" -ForegroundColor Green
            }
        }
    }

    if (Test-Path -LiteralPath $installDir) {
        if ($PSCmdlet.ShouldProcess($installDir, 'Remover diretorio de instalacao')) {
            Remove-Item -LiteralPath $installDir -Recurse -Force
            Write-Host "  Diretorio removido: $installDir" -ForegroundColor Green
        }
    } else {
        Write-Host "  Diretorio nao encontrado: $installDir" -ForegroundColor Yellow
    }

    if ($WhatIfPreference) {
        Write-Host ''
        Write-Host '  Simulacao concluida; nenhuma alteracao foi aplicada.' -ForegroundColor Yellow
        return
    }

    Write-Host ''
    Write-Host '  Desinstalacao concluida.' -ForegroundColor Green
    Write-Host '  Reinicie o PowerShell para descarregar o modulo da sessao atual.' -ForegroundColor White
    Write-Host ''
} catch {
    foreach ($entry in $profileBackups.GetEnumerator()) {
        if ($entry.Value -and (Test-Path -LiteralPath $entry.Value)) {
            Copy-Item -LiteralPath $entry.Value -Destination $entry.Key -Force
        }
    }
    Write-Error "Desinstalacao interrompida e perfis restaurados: $($_.Exception.Message)"
    exit 1
}
