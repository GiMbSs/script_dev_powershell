@{
    Severity = @('Error', 'Warning')
    ExcludeRules = @(
        # Os comandos curtos sao a API intencional de um pacote de atalhos.
        'PSUseApprovedVerbs',
        'PSUseSingularNouns',
        # A interface e interativa e usa cores; Write-Host e deliberado.
        'PSAvoidUsingWriteHost'
    )
    Rules = @{
        PSUseConsistentIndentation = @{
            Enable = $true
            Kind = 'space'
            IndentationSize = 4
        }
        PSUseConsistentWhitespace = @{
            Enable = $true
            CheckOpenBrace = $true
            CheckInnerBrace = $true
            CheckPipe = $true
            CheckSeparator = $true
        }
    }
}
