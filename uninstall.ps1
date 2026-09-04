#Requires -Version 5.1
<#
.SYNOPSIS
    Desinstalador do DevShortcuts
.DESCRIPTION
    Remove os atalhos do DevShortcuts do perfil do PowerShell e apaga o diretorio de instalacao
#>

$InstallDir = "$env:USERPROFILE\.devshortcuts"
$ProfileMarker = "# DevShortcuts"

Write-Host ""
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host "  Desinstalador DevShortcuts" -ForegroundColor Cyan
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Remover pasta de instalacao
if (Test-Path $InstallDir) {
    Remove-Item $InstallDir -Recurse -Force
    Write-Host "  Diretorio removido: $InstallDir" -ForegroundColor Green
} else {
    Write-Host "  Diretorio nao encontrado: $InstallDir" -ForegroundColor Yellow
}

# 2. Limpar perfis do PowerShell
$docPath = [Environment]::GetFolderPath('MyDocuments')
$psCoreProfile = Join-Path $docPath "PowerShell\Microsoft.PowerShell_profile.ps1"
$psWinProfile = Join-Path $docPath "WindowsPowerShell\Microsoft.PowerShell_profile.ps1"

$profilesToCheck = @($PROFILE, $psCoreProfile, $psWinProfile) | Select-Object -Unique

foreach ($profilePath in $profilesToCheck) {
    if ($profilePath -and (Test-Path $profilePath)) {
        $lines = Get-Content $profilePath
        $newLines = @()
        $removed = $false
        foreach ($line in $lines) {
            if ($line -match "devshortcuts\.ps1" -or $line -match "# DevShortcuts") {
                $removed = $true
                continue
            }
            $newLines += $line
        }
        if ($removed) {
            $newLines | Out-File -FilePath $profilePath -Encoding utf8
            Write-Host "  Removido do perfil: $profilePath" -ForegroundColor Green
        }
    }
}

Write-Host ""
Write-Host "  ========================================" -ForegroundColor Green
Write-Host "  Desinstalacao concluida!" -ForegroundColor Green
Write-Host "  ========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Reinicie o PowerShell para aplicar as mudancas." -ForegroundColor White
Write-Host ""
