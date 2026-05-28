#Requires -Version 5.1
<#
.SYNOPSIS
    Instalador do DevShortcuts
.DESCRIPTION
    Instala os atalhos do DevShortcuts no perfil do PowerShell
#>

$InstallDir = "$env:USERPROFILE\.devshortcuts"
$ProfileMarker = "# DevShortcuts"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host ""
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host "  Instalador DevShortcuts" -ForegroundColor Cyan
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path "$ScriptDir\devshortcuts.ps1")) {
    Write-Host "  ERRO: devshortcuts.ps1 nao encontrado!" -ForegroundColor Red
    Write-Host "  Certifique-se de que install.ps1 esta na mesma pasta que devshortcuts.ps1" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

if (-not (Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    Write-Host "  Diretorio criado: $InstallDir" -ForegroundColor Green
}

Copy-Item "$ScriptDir\devshortcuts.ps1" "$InstallDir\devshortcuts.ps1" -Force
Write-Host "  Script copiado para $InstallDir" -ForegroundColor Green

$profilePath = $PROFILE
$profileDir = Split-Path $profilePath -Parent

if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    Write-Host "  Diretorio do perfil criado" -ForegroundColor Green
}

$dotSourceLine = ". `"$InstallDir\devshortcuts.ps1`""

if (Test-Path $profilePath) {
    $content = Get-Content $profilePath -Raw
    if ($content -match "devshortcuts\.ps1") {
        Write-Host "  Ja instalado. Atualizando..." -ForegroundColor Yellow
        $lines = Get-Content $profilePath
        $newLines = @()
        foreach ($line in $lines) {
            if ($line -match "devshortcuts\.ps1" -or $line -match "DevShortcuts") {
                continue
            }
            $newLines += $line
        }
        $newLines += ""
        $newLines += $ProfileMarker
        $newLines += $dotSourceLine
        $newLines | Out-File -FilePath $profilePath -Encoding utf8
    } else {
        Add-Content -Path $profilePath -Value "" -Encoding utf8
        Add-Content -Path $profilePath -Value $ProfileMarker -Encoding utf8
        Add-Content -Path $profilePath -Value $dotSourceLine -Encoding utf8
        Write-Host "  Adicionado ao perfil do PowerShell" -ForegroundColor Green
    }
} else {
    $ProfileMarker | Out-File -FilePath $profilePath -Encoding utf8
    $dotSourceLine | Out-File -FilePath $profilePath -Append -Encoding utf8
    Write-Host "  Perfil criado: $profilePath" -ForegroundColor Green
}

Write-Host ""
Write-Host "  ========================================" -ForegroundColor Green
Write-Host "  Instalacao concluida com sucesso!" -ForegroundColor Green
Write-Host "  ========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Proximos passos:" -ForegroundColor White
Write-Host "  1. Reinicie o PowerShell, OU execute:" -ForegroundColor White
Write-Host "     . `$PROFILE" -ForegroundColor Yellow
Write-Host ""
Write-Host "  2. Teste com:" -ForegroundColor White
Write-Host "     devhelp" -ForegroundColor Yellow
Write-Host ""
