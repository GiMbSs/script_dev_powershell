BeforeAll {
    $script:RepoRoot = Split-Path $PSScriptRoot -Parent
    $script:ManifestPath = Join-Path $RepoRoot 'DevShortcuts\DevShortcuts.psd1'
    Import-Module $ManifestPath -Force -DisableNameChecking
}

AfterAll {
    Remove-Module DevShortcuts -Force -ErrorAction SilentlyContinue
}

Describe 'Manifesto e superficie publica' {
    It 'possui manifesto valido' {
        (Test-ModuleManifest $ManifestPath).Version.ToString() | Should -Be '2.3.0'
    }

    It 'exporta 67 atalhos e devhelp' {
        $commands = @(Get-Command -Module DevShortcuts -CommandType Function)
        $commands.Count | Should -Be 68
        $commands.Name | Should -Contain 'devhelp'
        $commands.Name | Should -Contain 'dev-doctor'
    }

    It 'mantem helpers privados' {
        Get-Command Get-VenvPath -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        Get-Command Invoke-DevExternal -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
    }
}

Describe 'Consistencia e seguranca do .env' {
    It 'compara chaves sem expor os valores dos arquivos' {
        InModuleScope DevShortcuts -Parameters @{ Root = $TestDrive } {
            param($Root)
            $projectRoot = Join-Path $Root 'env-compare'
            New-Item -ItemType Directory -Path $projectRoot -Force | Out-Null
            Push-Location $projectRoot
            try {
                @('APP_KEY=example', 'DB_URL=example', 'EMPTY_KEY=example') | Set-Content '.env.example'
                @('APP_KEY=actual-secret-value', 'EXTRA_KEY=another-secret', 'EMPTY_KEY=change-me') | Set-Content '.env'
                Mock Test-GitRepo { $false }

                $allOutput = @(env-check -Strict -PassThru 6>&1)
                $result = $allOutput | Where-Object { $_ -is [pscustomobject] -and $_.PSObject.Properties.Name -contains 'MissingKeys' }

                $result.MissingKeys | Should -Contain 'DB_URL'
                $result.ExtraKeys | Should -Contain 'EXTRA_KEY'
                $result.PlaceholderKeys | Should -Contain 'EMPTY_KEY'
                $result.IsValid | Should -BeFalse
                ($allOutput -join "`n") | Should -Not -Match 'actual-secret-value|another-secret|change-me'
            } finally {
                Pop-Location
            }
        }
    }

    It 'reprova possiveis arquivos sensiveis rastreados pelo Git' {
        InModuleScope DevShortcuts -Parameters @{ Root = $TestDrive } {
            param($Root)
            $projectRoot = Join-Path $Root 'env-git'
            New-Item -ItemType Directory -Path $projectRoot -Force | Out-Null
            Push-Location $projectRoot
            try {
                'APP_KEY=configured' | Set-Content '.env.example'
                'APP_KEY=configured' | Set-Content '.env'
                Mock Get-Command { [pscustomobject]@{ Name = 'git' } } -ParameterFilter { $Name -eq 'git' }
                Mock Test-GitRepo { $true }
                Mock Get-TrackedRiskFiles { @('.env', 'certs/private.key') }
                Mock Test-GitTrackedFile { $true }
                Mock Test-GitIgnoredFile { $false }

                $result = env-check -PassThru 6>&1 | Where-Object { $_ -is [pscustomobject] -and $_.PSObject.Properties.Name -contains 'TrackedRiskFiles' }

                $result.IsValid | Should -BeFalse
                $result.TrackedRiskFiles | Should -Contain '.env'
                $result.TrackedRiskFiles | Should -Contain 'certs/private.key'
                $result.Warnings -join ' ' | Should -Match 'ignore do Git'
            } finally {
                Pop-Location
            }
        }
    }
}

Describe 'Comandos unificados de projeto' {
    It 'usa uv para testes quando o projeto possui uv.lock' {
        InModuleScope DevShortcuts -Parameters @{ Root = $TestDrive } {
            param($Root)
            $projectRoot = Join-Path $Root 'python-uv'
            New-Item -ItemType Directory -Path $projectRoot -Force | Out-Null
            Push-Location $projectRoot
            try {
                '' | Set-Content 'pyproject.toml'
                '' | Set-Content 'uv.lock'
                Mock Get-Command { [pscustomobject]@{ Name = 'uv' } } -ParameterFilter { $Name -eq 'uv' }
                Mock Invoke-DevExternal {}

                dev-test

                Should -Invoke Invoke-DevExternal -Times 1 -ParameterFilter {
                    $Command -eq 'uv' -and ($Arguments -join ' ') -eq 'run python -m pytest'
                }
            } finally {
                Pop-Location
            }
        }
    }

    It 'usa pnpm e o script lint quando existe pnpm-lock.yaml' {
        InModuleScope DevShortcuts -Parameters @{ Root = $TestDrive } {
            param($Root)
            $projectRoot = Join-Path $Root 'node-pnpm'
            New-Item -ItemType Directory -Path $projectRoot -Force | Out-Null
            Push-Location $projectRoot
            try {
                '{"scripts":{"lint":"eslint ."}}' | Set-Content 'package.json'
                '' | Set-Content 'pnpm-lock.yaml'
                Mock Get-Command { [pscustomobject]@{ Name = 'pnpm' } } -ParameterFilter { $Name -eq 'pnpm' }
                Mock Invoke-DevExternal {}

                dev-lint

                Should -Invoke Invoke-DevExternal -Times 1 -ParameterFilter {
                    $Command -eq 'pnpm' -and ($Arguments -join ' ') -eq 'run lint'
                }
            } finally {
                Pop-Location
            }
        }
    }

    It 'nao improvisa um comando Node quando o script solicitado nao existe' {
        InModuleScope DevShortcuts -Parameters @{ Root = $TestDrive } {
            param($Root)
            $projectRoot = Join-Path $Root 'node-missing-script'
            New-Item -ItemType Directory -Path $projectRoot -Force | Out-Null
            Push-Location $projectRoot
            try {
                '{"scripts":{"test":"vitest"}}' | Set-Content 'package.json'
                Mock Get-Command { [pscustomobject]@{ Name = 'npm' } } -ParameterFilter { $Name -eq 'npm' }
                Mock Invoke-DevExternal {}

                { dev-format } | Should -Throw "*script 'format'*"
                Should -Invoke Invoke-DevExternal -Times 0
            } finally {
                Pop-Location
            }
        }
    }
}

Describe 'Diagnostico do ambiente' {
    It 'retorna verificacoes estruturadas sem falhar por ferramentas opcionais ausentes' {
        $result = dev-doctor -PassThru 6>&1 | Where-Object { $_ -is [pscustomobject] -and $_.PSObject.Properties.Name -contains 'Checks' }
        $result | Should -Not -BeNullOrEmpty
        $result.Checks.Name | Should -Contain 'PowerShell'
        $result.Checks.Name | Should -Contain 'PATH'
        $result.Checks.Name | Should -Contain 'Permissao de escrita'
        @($result.Checks | Where-Object { $_.Status -notin @('OK', 'WARN', 'FAIL') }).Count | Should -Be 0
    }

    It 'mantem helpers de diagnostico privados' {
        Get-Command Test-DevCommand -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        Get-Command Test-CurrentDirectoryWritable -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
    }
}

Describe 'Ambientes Python' {
    It 'nao confunde arquivo .env com virtualenv' {
        InModuleScope DevShortcuts -Parameters @{ Root = $TestDrive } {
            param($Root)
            Push-Location $Root
            try {
                'APP_ENV=test' | Set-Content '.env'
                Get-VenvPath | Should -BeNullOrEmpty
            } finally {
                Pop-Location
            }
        }
    }

    It 'env-new gera chaves aleatorias com os tamanhos esperados' {
        Push-Location $TestDrive
        try {
            env-new 'generated.env'
            $content = Get-Content 'generated.env' -Raw
            $content | Should -Match 'SECRET_KEY=[0-9a-f]{64}'
            $content | Should -Match 'JWT_SECRET=[0-9a-f]{32}'
        } finally {
            Pop-Location
        }
    }

    It 'ml-env envia cada pacote como argumento separado' {
        InModuleScope DevShortcuts {
            Mock Enable-Venv { $true }
            Mock Get-VenvPath { '.venv' }
            Mock Invoke-DevExternal {}
            ml-env 2
            Should -Invoke Invoke-DevExternal -Times 1 -ParameterFilter {
                $Command -eq 'pip' -and
                $Arguments.Count -eq 9 -and
                $Arguments[0] -eq 'install' -and
                $Arguments[1] -eq 'numpy' -and
                $Arguments[-1] -eq 'torchvision'
            }
        }
    }
}

Describe 'Git' {
    It 'gpull sem upstream usa remote e branch sem opcao -u' {
        InModuleScope DevShortcuts {
            Mock Test-GitRepo { $true }
            Mock Get-CurrentBranch { 'main' }
            Mock Get-RemoteUrl { 'https://example.invalid/repo.git' }
            Mock git {
                if ($args[0] -eq 'rev-parse') { return $null }
            }
            gpull origin main
            Should -Invoke git -Times 1 -ParameterFilter {
                $args[0] -eq 'pull' -and $args[1] -eq 'origin' -and $args[2] -eq 'main' -and $args -notcontains '-u'
            }
        }
    }

    It 'gpush respeita remote e branch explicitos quando existe upstream' {
        InModuleScope DevShortcuts {
            Mock Test-GitRepo { $true }
            Mock Get-CurrentBranch { 'main' }
            Mock Get-RemoteUrl { 'https://example.invalid/repo.git' }
            Mock git {
                if ($args[0] -eq 'rev-parse') { return 'origin/main' }
            }
            gpush upstream feature
            Should -Invoke git -Times 1 -ParameterFilter {
                $args[0] -eq 'push' -and $args[1] -eq 'upstream' -and $args[2] -eq 'feature'
            }
        }
    }
}

Describe 'Geradores e seguranca' {
    It 'dinit gera Compose valido sem gravar a senha no YAML' {
        InModuleScope DevShortcuts -Parameters @{ Root = $TestDrive } {
            param($Root)
            Push-Location $Root
            try {
                @(
                    'APP_NAME=audit', 'APP_PORT=8765', 'DB_HOST=db', 'DB_PORT=5432',
                    'DB_NAME=audit', 'DB_USER=audit', 'DB_PASSWORD=test-only',
                    'REDIS_URL=redis://redis:6379'
                ) | Set-Content '.env'
                '' | Set-Content 'requirements.txt'
                dinit
                Test-Path 'Dockerfile' | Should -BeTrue
                Test-Path 'docker-compose.yml' | Should -BeTrue
                $compose = Get-Content 'docker-compose.yml' -Raw
                $compose | Should -Not -Match 'test-only'
                $compose | Should -Match '\$\{DB_PASSWORD:'
            } finally {
                Pop-Location
            }
        }
    }

    It 'protege scripts existentes sem -Force' {
        Push-Location $TestDrive
        try {
            'sentinela' | Set-Content 'existing.py'
            script-new existing
            (Get-Content 'existing.py' -Raw).Trim() | Should -Be 'sentinela'
            script-new existing -Force
            Get-Content 'existing.py' -Raw | Should -Match 'def main'
        } finally {
            Pop-Location
        }
    }

    It 'gera artefatos Python compilaveis dentro de um venv' -Skip:(-not (Get-Command python -ErrorAction SilentlyContinue)) {
        Push-Location $TestDrive
        try {
            fastapi-new api
            script-new worker
            pyvenv .venv
            & '.\.venv\Scripts\python.exe' -m py_compile 'api\main.py' 'worker.py'
            $LASTEXITCODE | Should -Be 0
        } finally {
            Pop-Location
        }
    }

    It 'gera notebooks com JSON valido' {
        Push-Location $TestDrive
        try {
            nb-new analysis
            ml-notebook model
            { Get-Content 'analysis.ipynb' -Raw | ConvertFrom-Json } | Should -Not -Throw
            { Get-Content 'model.ipynb' -Raw | ConvertFrom-Json } | Should -Not -Throw
        } finally {
            Pop-Location
        }
    }

    It 'expoe WhatIf nas operacoes destrutivas' {
        (Get-Command dclean).Parameters.Keys | Should -Contain 'WhatIf'
        (Get-Command recycle).Parameters.Keys | Should -Contain 'WhatIf'
        (Get-Command port).Parameters.Keys | Should -Contain 'WhatIf'
    }

    It 'calcula potencia e bloqueia chamadas arbitrarias' {
        $valid = py-calc '2^10 + 50' 6>&1 | Out-String
        $invalid = py-calc '__import__("os").getcwd()' 6>&1 | Out-String
        $valid | Should -Match '1074'
        $invalid | Should -Match 'nao permitida'
    }
}

Describe 'Instalacao isolada' {
    It 'instala de forma idempotente e desinstala preservando o perfil' {
        $installRoot = Join-Path $TestDrive '.devshortcuts'
        $profilePath = Join-Path $TestDrive 'profile.ps1'
        '# linha do usuario' | Set-Content $profilePath

        & (Join-Path $RepoRoot 'install.ps1') -InstallRoot $installRoot -ProfilePaths $profilePath
        & (Join-Path $RepoRoot 'install.ps1') -InstallRoot $installRoot -ProfilePaths $profilePath

        Test-Path (Join-Path $installRoot 'DevShortcuts\DevShortcuts.psd1') | Should -BeTrue
        $profileContent = Get-Content $profilePath -Raw
        ([regex]::Matches($profileContent, '# >>> DevShortcuts >>>')).Count | Should -Be 1
        $profileContent | Should -Match '# linha do usuario'

        & (Join-Path $RepoRoot 'uninstall.ps1') -InstallRoot $installRoot -ProfilePaths $profilePath -Force
        Test-Path $installRoot | Should -BeFalse
        Get-Content $profilePath -Raw | Should -Match '# linha do usuario'
        Get-Content $profilePath -Raw | Should -Not -Match '# >>> DevShortcuts >>>'
    }
}
