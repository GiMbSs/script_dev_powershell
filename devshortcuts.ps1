#Requires -Version 5.1
<#
.SYNOPSIS
    Carregador de compatibilidade do DevShortcuts.
.DESCRIPTION
    Mantem a instalacao antiga por dot-sourcing e importa o modulo DevShortcuts.
#>

$manifestPath = Join-Path $PSScriptRoot 'DevShortcuts\DevShortcuts.psd1'
if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
    throw "Modulo DevShortcuts nao encontrado em: $manifestPath"
}

Import-Module -Name $manifestPath -Force -Global -DisableNameChecking
