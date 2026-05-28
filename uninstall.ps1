#Requires -Version 5.1
<#
.SYNOPSIS
    Desinstalador do DevShortcuts
.DESCRIPTION
    Remove os atalhos do DevShortcuts do perfil do PowerShell
#>

$InstallDir = "$env:USERPROFILE\.devshortcuts"
$ProfileMarker = "# DevShortcuts"

Write-Host ""
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host "  Desinstalador DevShortcuts" -ForegroundColor Cyan
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host ""

if (Test-Path $InstallDir) {
    Remove-Item $InstallDir -Recurse -Force
    Write-Host "  Diretorio removido: $InstallDir" -ForegroundColor Green
} else {
    Write-Host "  Diretorio nao encontrado: $InstallDir" -ForegroundColor Yellow
}

$profilePath = $PROFILE
if (Test-Path $profilePath) {
    $lines = Get-Content $profilePath
    $newLines = @()
    $removed = $false
    foreach ($line in $lines) {
        if ($line -match "devshortcuts\.ps1" -or $line -match "DevShortcuts") {
            $removed = $true
            continue
        }
        $newLines += $line
    }
    if ($removed) {
        $newLines | Out-File -FilePath $profilePath -Encoding utf8
        Write-Host "  Removido do perfil do PowerShell" -ForegroundColor Green
    } else {
        Write-Host "  Nenhuma entrada encontrada no perfil" -ForegroundColor Yellow
    }
} else {
    Write-Host "  Perfil nao encontrado: $profilePath" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "  ========================================" -ForegroundColor Green
Write-Host "  Desinstalacao concluida!" -ForegroundColor Green
Write-Host "  ========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Reinicie o PowerShell para aplicar as mudancas." -ForegroundColor White
Write-Host ""
