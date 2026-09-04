#Requires -Version 5.1
<#
.SYNOPSIS
    Instalador do DevShortcuts
.DESCRIPTION
    Instala os atalhos do DevShortcuts no perfil do PowerShell (Windows PowerShell e PowerShell 7+)
#>

$InstallDir = "$env:USERPROFILE\.devshortcuts"
$ProfileMarker = "# DevShortcuts"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host ""
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host "  Instalador DevShortcuts v2.1" -ForegroundColor Cyan
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Validar presenca do script principal
if (-not (Test-Path "$ScriptDir\devshortcuts.ps1")) {
    Write-Host "  ERRO: devshortcuts.ps1 nao encontrado!" -ForegroundColor Red
    Write-Host "  Certifique-se de que install.ps1 esta na mesma pasta que devshortcuts.ps1" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

# 2. Criar diretorio de instalacao
if (-not (Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    Write-Host "  Diretorio criado: $InstallDir" -ForegroundColor Green
}

# 3. Copiar script
Copy-Item "$ScriptDir\devshortcuts.ps1" "$InstallDir\devshortcuts.ps1" -Force
Write-Host "  Script copiado para $InstallDir\devshortcuts.ps1" -ForegroundColor Green

# 4. Configurar perfis do PowerShell
$dotSourceLine = ". `"$InstallDir\devshortcuts.ps1`""

# Coletar perfis relevantes (perfil atual e possiveis perfis do Core / WinPS)
$profilesToUpdate = @($PROFILE)

# Adicionar perfil do PowerShell 7+ e 5.1 se existirem
$docPath = [Environment]::GetFolderPath('MyDocuments')
$psCoreProfile = Join-Path $docPath "PowerShell\Microsoft.PowerShell_profile.ps1"
$psWinProfile = Join-Path $docPath "WindowsPowerShell\Microsoft.PowerShell_profile.ps1"

foreach ($p in @($psCoreProfile, $psWinProfile)) {
    if ($p -and ($profilesToUpdate -notcontains $p) -and (Test-Path (Split-Path $p -Parent))) {
        $profilesToUpdate += $p
    }
}

foreach ($targetProfile in $profilesToUpdate) {
    $profileDir = Split-Path $targetProfile -Parent
    if (-not (Test-Path $profileDir)) {
        New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    }

    if (Test-Path $targetProfile) {
        $content = Get-Content $targetProfile -Raw -ErrorAction SilentlyContinue
        if ($content -match "devshortcuts\.ps1") {
            Write-Host "  Atualizando entrada em: $targetProfile" -ForegroundColor Yellow
            $lines = Get-Content $targetProfile
            $newLines = @()
            foreach ($line in $lines) {
                if ($line -match "devshortcuts\.ps1" -or $line -match "# DevShortcuts") {
                    continue
                }
                $newLines += $line
            }
            $newLines += ""
            $newLines += $ProfileMarker
            $newLines += $dotSourceLine
            $newLines | Out-File -FilePath $targetProfile -Encoding utf8
        } else {
            Add-Content -Path $targetProfile -Value "" -Encoding utf8
            Add-Content -Path $targetProfile -Value $ProfileMarker -Encoding utf8
            Add-Content -Path $targetProfile -Value $dotSourceLine -Encoding utf8
            Write-Host "  Adicionado ao perfil: $targetProfile" -ForegroundColor Green
        }
    } else {
        $ProfileMarker | Out-File -FilePath $targetProfile -Encoding utf8
        $dotSourceLine | Out-File -FilePath $targetProfile -Append -Encoding utf8
        Write-Host "  Perfil criado e configurado: $targetProfile" -ForegroundColor Green
    }
}

# 5. Checar Politica de Execucao
$currentPolicy = Get-ExecutionPolicy -Scope CurrentUser
$procPolicy = Get-ExecutionPolicy
if ($currentPolicy -eq 'Restricted' -or ($currentPolicy -eq 'Undefined' -and $procPolicy -eq 'Restricted')) {
    Write-Host ""
    Write-Host "  AVISO: Sua ExecutionPolicy atual pode bloquear scripts." -ForegroundColor Yellow
    Write-Host "  Para permitir a execucao dos atalhos no seu usuario, execute:" -ForegroundColor White
    Write-Host "    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser" -ForegroundColor Green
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
Write-Host "  2. Teste o sistema com:" -ForegroundColor White
Write-Host "     devhelp" -ForegroundColor Yellow
Write-Host ""
