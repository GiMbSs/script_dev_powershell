@{
    RootModule = 'DevShortcuts.psm1'
    ModuleVersion = '2.3.0'
    GUID = '37c0400b-53f8-4e9e-aa89-c10e84030373'
    Author = 'DevShortcuts'
    CompanyName = 'Community'
    Copyright = '(c) DevShortcuts. Todos os direitos reservados.'
    Description = 'Atalhos PowerShell para tarefas cotidianas de desenvolvimento no Windows.'
    PowerShellVersion = '5.1'
    CompatiblePSEditions = @('Desktop', 'Core')
    FunctionsToExport = @(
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
    CmdletsToExport = @()
    VariablesToExport = @()
    AliasesToExport = @()
    PrivateData = @{
        PSData = @{
            Tags = @('Developer', 'Git', 'Docker', 'Python', 'Windows')
        }
    }
}
