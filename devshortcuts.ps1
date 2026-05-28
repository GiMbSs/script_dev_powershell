#Requires -Version 5.1
<#
.SYNOPSIS
    DevShortcuts - Atalhos para tarefas cotidianas no Windows
.DESCRIPTION
    Colecao de atalhos para Git, Docker, .env, Dev, Sistema, Web, Data, ML e mais.
    Use 'devhelp' para ver todos os grupos.
.NOTES
    Versao: 2.0.0
    Autor: DevShortcuts
#>

$Script:Version = '2.0.0'

# ============================================================
#  FUNCOES AUXILIARES
# ============================================================

function global:Enable-Venv {
    if (Test-Path "venv\Scripts\Activate.ps1") {
        Write-Host 'Ativando venv...' -ForegroundColor Green
        & ".\venv\Scripts\Activate.ps1"
        return $true
    } elseif (Test-Path ".venv\Scripts\Activate.ps1") {
        Write-Host 'Ativando .venv...' -ForegroundColor Green
        & ".\.venv\Scripts\Activate.ps1"
        return $true
    }
    return $false
}

# ============================================================
#  AJUDA
# ============================================================

function global:Show-DevHelp {
    param([string]$Group)

    if ($Group) {
        switch ($Group.ToLower()) {
            'git'         { Show-GitHelp }
            'docker'      { Show-DockerHelp }
            'env'         { Show-EnvHelp }
            'dev'         { Show-DevHelpGroup }
            'sys'         { Show-SysHelp }
            'web'         { Show-WebHelp }
            'data'        { Show-DataHelp }
            'auto'        { Show-AutoHelp }
            'ml'          { Show-MLHelp }
            'ops'         { Show-OpsHelp }
            'study'       { Show-StudyHelp }
            'tools'       { Show-ToolsHelp }
            'mkproj'      { Show-MkprojHelp }
            'env-new'     { Show-EnvNewHelp }
            'dj-start'    { Show-DjStartHelp }
            'dj-app'      { Show-DjAppHelp }
            'flask-new'   { Show-FlaskNewHelp }
            'fastapi-new' { Show-FastapiNewHelp }
            'ml-env'      { Show-MlEnvHelp }
            'ml-notebook' { Show-MlNotebookHelp }
            'py-lint'     { Show-PyLintHelp }
            'api-test'    { Show-ApiTestHelp }
            'nb-new'      { Show-NbNewHelp }
            'script-new'  { Show-ScriptNewHelp }
            'study-new'   { Show-StudyNewHelp }
            'py-encode'   { Show-PyEncodeHelp }
            'py-hash'     { Show-PyHashHelp }
            'deploy-check'{ Show-DeployCheckHelp }
            'serve'       { Show-ServeHelp }
            'deps'        { Show-DepsHelp }
            default       {
                Write-Host ''
                Write-Host ('  [' + $Group + '] nao encontrado') -ForegroundColor Red
                Write-Host ''
                Write-Host '  Grupos disponiveis:' -ForegroundColor Yellow
                Write-Host '    git, docker, env, dev, sys, web, data, auto, ml, ops, study, tools' -ForegroundColor White
                Write-Host ''
                Write-Host '  Comandos com ajuda detalhada:' -ForegroundColor Yellow
                Write-Host '    mkproj, env-new, dj-start, dj-app, flask-new, fastapi-new,' -ForegroundColor White
                Write-Host '    ml-env, ml-notebook, py-lint, api-test, nb-new, script-new,' -ForegroundColor White
                Write-Host '    study-new, py-encode, py-hash, deploy-check, serve, deps' -ForegroundColor White
                Write-Host ''
                Write-Host '  Uso: ' -NoNewline -ForegroundColor Cyan
                Write-Host 'devhelp <grupo ou comando>' -ForegroundColor Green
                Write-Host '  Ex: ' -NoNewline -ForegroundColor DarkGray
                Write-Host 'devhelp web' -ForegroundColor White -NoNewline
                Write-Host ' ou ' -NoNewline -ForegroundColor DarkGray
                Write-Host 'devhelp mkproj' -ForegroundColor White
                Write-Host ''
            }
        }
        return
    }

    Write-Host ''
    Write-Host ('  DevShortcuts v' + $Script:Version + ' - Atalhos para o dia a dia') -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Grupo        Atalhos   Descricao' -ForegroundColor White
    Write-Host '  -----        -------   ---------' -ForegroundColor DarkGray
    Write-Host '  ' -NoNewline; Write-Host 'git          11        ' -ForegroundColor Green -NoNewline; Write-Host 'Comandos Git [status, commit, push...]'
    Write-Host '  ' -NoNewline; Write-Host 'docker       10        ' -ForegroundColor Green -NoNewline; Write-Host 'Gerenciar containers e compose'
    Write-Host '  ' -NoNewline; Write-Host 'env          4         ' -ForegroundColor Green -NoNewline; Write-Host 'Arquivos .env e variaveis'
    Write-Host '  ' -NoNewline; Write-Host 'dev          5         ' -ForegroundColor Green -NoNewline; Write-Host 'Projeto, deps e servidores'
    Write-Host '  ' -NoNewline; Write-Host 'sys          5         ' -ForegroundColor Green -NoNewline; Write-Host 'Utilidades do sistema'
    Write-Host '  ' -NoNewline; Write-Host 'web          5         ' -ForegroundColor Green -NoNewline; Write-Host 'Django, Flask, FastAPI'
    Write-Host '  ' -NoNewline; Write-Host 'data         4         ' -ForegroundColor Green -NoNewline; Write-Host 'Jupyter, CSV, analise de dados'
    Write-Host '  ' -NoNewline; Write-Host 'auto         3         ' -ForegroundColor Green -NoNewline; Write-Host 'Scripts, linting, automacao'
    Write-Host '  ' -NoNewline; Write-Host 'ml           2         ' -ForegroundColor Green -NoNewline; Write-Host 'Machine Learning e notebooks'
    Write-Host '  ' -NoNewline; Write-Host 'ops          4         ' -ForegroundColor Green -NoNewline; Write-Host 'Deploy, requirements, git init'
    Write-Host '  ' -NoNewline; Write-Host 'study        4         ' -ForegroundColor Green -NoNewline; Write-Host 'Estudo e organizacao'
    Write-Host '  ' -NoNewline; Write-Host 'tools        4         ' -ForegroundColor Green -NoNewline; Write-Host 'Calculadora, JSON, hash, encode'
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'devhelp <grupo>' -ForegroundColor Yellow -NoNewline
    Write-Host '    Ex: devhelp web'
    Write-Host '       ' -NoNewline -ForegroundColor White
    Write-Host 'devhelp <comando>' -ForegroundColor Yellow -NoNewline
    Write-Host ' Ex: devhelp mkproj'
    Write-Host ''
}

function global:Show-GitHelp {
    Write-Host ''
    Write-Host '  Git - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'gs       ' -ForegroundColor Green -NoNewline; Write-Host 'git status'
    Write-Host '  ' -NoNewline; Write-Host 'ga       ' -ForegroundColor Green -NoNewline; Write-Host 'git add .'
    Write-Host '  ' -NoNewline; Write-Host 'gcom     ' -ForegroundColor Green -NoNewline; Write-Host 'git commit [prompt interativo]'
    Write-Host '  ' -NoNewline; Write-Host 'gpush    ' -ForegroundColor Green -NoNewline; Write-Host 'git push [detecta remote/branch]'
    Write-Host '  ' -NoNewline; Write-Host 'gpull    ' -ForegroundColor Green -NoNewline; Write-Host 'git pull [detecta remote/branch]'
    Write-Host '  ' -NoNewline; Write-Host 'glog     ' -ForegroundColor Green -NoNewline; Write-Host 'git log --oneline --graph [ultimos 20]'
    Write-Host '  ' -NoNewline; Write-Host 'gb       ' -ForegroundColor Green -NoNewline; Write-Host 'git branch'
    Write-Host '  ' -NoNewline; Write-Host 'gco      ' -ForegroundColor Green -NoNewline; Write-Host 'git checkout [prompt de branches]'
    Write-Host '  ' -NoNewline; Write-Host 'gdiff    ' -ForegroundColor Green -NoNewline; Write-Host 'git diff'
    Write-Host '  ' -NoNewline; Write-Host 'gnew     ' -ForegroundColor Green -NoNewline; Write-Host 'Cria nova branch [escolha base]'
    Write-Host '  ' -NoNewline; Write-Host 'ginit    ' -ForegroundColor Green -NoNewline; Write-Host 'Inicializa repositorio [semi-automatico]'
    Write-Host ''
}

function global:Show-DockerHelp {
    Write-Host ''
    Write-Host '  Docker - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'dps        ' -ForegroundColor Green -NoNewline; Write-Host 'docker ps [containers ativos]'
    Write-Host '  ' -NoNewline; Write-Host 'dpsa       ' -ForegroundColor Green -NoNewline; Write-Host 'docker ps -a [todos os containers]'
    Write-Host '  ' -NoNewline; Write-Host 'dimg       ' -ForegroundColor Green -NoNewline; Write-Host 'docker images'
    Write-Host '  ' -NoNewline; Write-Host 'dup        ' -ForegroundColor Green -NoNewline; Write-Host 'docker compose up -d'
    Write-Host '  ' -NoNewline; Write-Host 'ddown      ' -ForegroundColor Green -NoNewline; Write-Host 'docker compose down'
    Write-Host '  ' -NoNewline; Write-Host 'drestart   ' -ForegroundColor Green -NoNewline; Write-Host 'docker compose restart'
    Write-Host '  ' -NoNewline; Write-Host 'dlogs      ' -ForegroundColor Green -NoNewline; Write-Host 'docker compose logs -f'
    Write-Host '  ' -NoNewline; Write-Host 'dexec      ' -ForegroundColor Green -NoNewline; Write-Host 'docker exec -it [prompt de container]'
    Write-Host '  ' -NoNewline; Write-Host 'dclean     ' -ForegroundColor Green -NoNewline; Write-Host 'Remove containers e imagens paradas'
    Write-Host '  ' -NoNewline; Write-Host 'dinit      ' -ForegroundColor Green -NoNewline; Write-Host 'Gera Dockerfile e compose personalizados'
    Write-Host ''
}

function global:Show-EnvHelp {
    Write-Host ''
    Write-Host '  .env - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'env-new    ' -ForegroundColor Green -NoNewline; Write-Host 'Cria .env padrao com template'
    Write-Host '  ' -NoNewline; Write-Host 'env-edit   ' -ForegroundColor Green -NoNewline; Write-Host 'Abre .env no editor'
    Write-Host '  ' -NoNewline; Write-Host 'env-show   ' -ForegroundColor Green -NoNewline; Write-Host 'Exibe .env [mascarando secrets]'
    Write-Host '  ' -NoNewline; Write-Host 'env-copy   ' -ForegroundColor Green -NoNewline; Write-Host 'Copia .env.example para .env'
    Write-Host ''
}

function global:Show-DevHelpGroup {
    Write-Host ''
    Write-Host '  Dev - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'serve      ' -ForegroundColor Green -NoNewline; Write-Host 'Inicia servidor local [detecta tipo]'
    Write-Host '  ' -NoNewline; Write-Host 'deps       ' -ForegroundColor Green -NoNewline; Write-Host 'Instala dependencias [pip, npm, etc.]'
    Write-Host '  ' -NoNewline; Write-Host 'mkproj     ' -ForegroundColor Green -NoNewline; Write-Host 'Cria estrutura basica de projeto'
    Write-Host '  ' -NoNewline; Write-Host 'pyvenv     ' -ForegroundColor Green -NoNewline; Write-Host 'Cria e ativa virtualenv Python'
    Write-Host '  ' -NoNewline; Write-Host 'port       ' -ForegroundColor Green -NoNewline; Write-Host 'Mostra processos em uma porta'
    Write-Host ''
}

function global:Show-SysHelp {
    Write-Host ''
    Write-Host '  Sistema - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'myip       ' -ForegroundColor Green -NoNewline; Write-Host 'Mostra IP local e publico'
    Write-Host '  ' -NoNewline; Write-Host 'flush-dns  ' -ForegroundColor Green -NoNewline; Write-Host 'Limpa cache DNS'
    Write-Host '  ' -NoNewline; Write-Host 'sysinfo    ' -ForegroundColor Green -NoNewline; Write-Host 'Info do sistema [CPU, RAM, disco]'
    Write-Host '  ' -NoNewline; Write-Host 'recycle    ' -ForegroundColor Green -NoNewline; Write-Host 'Limpa lixeira'
    Write-Host '  ' -NoNewline; Write-Host 'path-edit  ' -ForegroundColor Green -NoNewline; Write-Host 'Abre editor de PATH do Windows'
    Write-Host ''
}

function global:Show-WebHelp {
    Write-Host ''
    Write-Host '  Web Dev - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'dj-start   ' -ForegroundColor Green -NoNewline; Write-Host 'Cria projeto Django completo'
    Write-Host '  ' -NoNewline; Write-Host 'dj-app     ' -ForegroundColor Green -NoNewline; Write-Host 'Cria novo app Django com estrutura'
    Write-Host '  ' -NoNewline; Write-Host 'flask-new  ' -ForegroundColor Green -NoNewline; Write-Host 'Cria projeto Flask basico'
    Write-Host '  ' -NoNewline; Write-Host 'fastapi-new' -ForegroundColor Green -NoNewline; Write-Host 'Cria projeto FastAPI moderno'
    Write-Host '  ' -NoNewline; Write-Host 'api-test   ' -ForegroundColor Green -NoNewline; Write-Host 'Testa API com requisicao HTTP'
    Write-Host ''
}

function global:Show-DataHelp {
    Write-Host ''
    Write-Host '  Data Science - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'jup        ' -ForegroundColor Green -NoNewline; Write-Host 'Inicia Jupyter Notebook/Lab'
    Write-Host '  ' -NoNewline; Write-Host 'nb-new     ' -ForegroundColor Green -NoNewline; Write-Host 'Cria notebook com imports padrao'
    Write-Host '  ' -NoNewline; Write-Host 'csv-view   ' -ForegroundColor Green -NoNewline; Write-Host 'Visualiza CSV no terminal'
    Write-Host '  ' -NoNewline; Write-Host 'data-check ' -ForegroundColor Green -NoNewline; Write-Host 'Info basica de dataset [shape, nulls]'
    Write-Host ''
}

function global:Show-AutoHelp {
    Write-Host ''
    Write-Host '  Automacao - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'script-new ' -ForegroundColor Green -NoNewline; Write-Host 'Cria script Python com estrutura'
    Write-Host '  ' -NoNewline; Write-Host 'py-run     ' -ForegroundColor Green -NoNewline; Write-Host 'Executa script com tratamento de erros'
    Write-Host '  ' -NoNewline; Write-Host 'py-lint    ' -ForegroundColor Green -NoNewline; Write-Host 'Roda linting [flake8/black/isort]'
    Write-Host ''
}

function global:Show-MLHelp {
    Write-Host ''
    Write-Host '  Machine Learning - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'ml-env     ' -ForegroundColor Green -NoNewline; Write-Host 'Cria ambiente com libs de ML'
    Write-Host '  ' -NoNewline; Write-Host 'ml-notebook' -ForegroundColor Green -NoNewline; Write-Host 'Cria notebook com template de ML'
    Write-Host ''
}

function global:Show-OpsHelp {
    Write-Host ''
    Write-Host '  DevOps - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'req-gen    ' -ForegroundColor Green -NoNewline; Write-Host 'Gera requirements.txt do ambiente'
    Write-Host '  ' -NoNewline; Write-Host 'req-freeze ' -ForegroundColor Green -NoNewline; Write-Host 'Congela dependencias com versoes'
    Write-Host '  ' -NoNewline; Write-Host 'deploy-check' -ForegroundColor Green -NoNewline; Write-Host 'Verifica se projeto esta pronto'
    Write-Host '  ' -NoNewline; Write-Host 'gh-init    ' -ForegroundColor Green -NoNewline; Write-Host 'Inicializa repo Git com primeiro commit'
    Write-Host ''
}

function global:Show-StudyHelp {
    Write-Host ''
    Write-Host '  Estudo - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'study-new  ' -ForegroundColor Green -NoNewline; Write-Host 'Cria pasta de estudo com notebook'
    Write-Host '  ' -NoNewline; Write-Host 'py-version ' -ForegroundColor Green -NoNewline; Write-Host 'Mostra versao Python e pacotes'
    Write-Host '  ' -NoNewline; Write-Host 'py-upgrade ' -ForegroundColor Green -NoNewline; Write-Host 'Atualiza pip e pacotes comuns'
    Write-Host '  ' -NoNewline; Write-Host 'doc-search ' -ForegroundColor Green -NoNewline; Write-Host 'Busca na documentacao Python'
    Write-Host ''
}

function global:Show-ToolsHelp {
    Write-Host ''
    Write-Host '  Utilitarios - Atalhos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  ' -NoNewline; Write-Host 'py-calc    ' -ForegroundColor Green -NoNewline; Write-Host 'Calculadora rapida [eval Python]'
    Write-Host '  ' -NoNewline; Write-Host 'py-json    ' -ForegroundColor Green -NoNewline; Write-Host 'Formata/beautifica JSON'
    Write-Host '  ' -NoNewline; Write-Host 'py-encode  ' -ForegroundColor Green -NoNewline; Write-Host 'Codifica/decodifica base64, URL'
    Write-Host '  ' -NoNewline; Write-Host 'py-hash    ' -ForegroundColor Green -NoNewline; Write-Host 'Gera hash MD5/SHA256 de arquivo'
    Write-Host ''
}

function global:Show-DjStartHelp {
    Write-Host ''
    Write-Host '  dj-start - Criar projeto Django' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'dj-start' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Cria projeto Django completo com estrutura organizada.'
    Write-Host '    Executa django-admin startproject e cria pastas adicionais.'
    Write-Host ''
    Write-Host '  Estrutura criada:' -ForegroundColor Yellow
    Write-Host '    projeto/' -ForegroundColor White
    Write-Host '    ├── manage.py' -ForegroundColor DarkGray
    Write-Host '    ├── projeto/' -ForegroundColor DarkGray
    Write-Host '    │   ├── settings.py' -ForegroundColor DarkGray
    Write-Host '    │   ├── urls.py' -ForegroundColor DarkGray
    Write-Host '    │   └── wsgi.py' -ForegroundColor DarkGray
    Write-Host '    ├── apps/             ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Pasta para apps Django'
    Write-Host '    │   └── __init__.py' -ForegroundColor DarkGray
    Write-Host '    ├── static/           ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Arquivos estaticos [CSS, JS, imagens]'
    Write-Host '    ├── templates/        ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Templates HTML globais'
    Write-Host '    └── media/            ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Arquivos de upload'
    Write-Host ''
    Write-Host '  Requisitos:' -ForegroundColor Yellow
    Write-Host '    pip install django' -ForegroundColor White
    Write-Host ''
    Write-Host '  Proximos passos:' -ForegroundColor Yellow
    Write-Host '    dj-app              ' -ForegroundColor Green -NoNewline; Write-Host '# Criar app Django'
    Write-Host '    python manage.py runserver' -ForegroundColor Green -NoNewline; Write-Host '# Iniciar servidor'
    Write-Host ''
}

function global:Show-DjAppHelp {
    Write-Host ''
    Write-Host '  dj-app - Criar app Django' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'dj-app' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Cria app Django com estrutura organizada de templates e URLs.'
    Write-Host '    Deve ser executado dentro de um projeto Django.'
    Write-Host ''
    Write-Host '  Estrutura criada:' -ForegroundColor Yellow
    Write-Host '    app/' -ForegroundColor White
    Write-Host '    ├── __init__.py' -ForegroundColor DarkGray
    Write-Host '    ├── admin.py' -ForegroundColor DarkGray
    Write-Host '    ├── apps.py' -ForegroundColor DarkGray
    Write-Host '    ├── models.py' -ForegroundColor DarkGray
    Write-Host '    ├── views.py' -ForegroundColor DarkGray
    Write-Host '    ├── tests.py' -ForegroundColor DarkGray
    Write-Host '    ├── migrations/' -ForegroundColor DarkGray
    Write-Host '    ├── templates/' -ForegroundColor DarkGray
    Write-Host '    │   └── app/' -ForegroundColor DarkGray
    Write-Host '    └── urls/' -ForegroundColor DarkGray
    Write-Host '        └── __init__.py' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Requisitos:' -ForegroundColor Yellow
    Write-Host '    Estar dentro de um projeto Django [ter manage.py]' -ForegroundColor White
    Write-Host ''
}

function global:Show-FlaskNewHelp {
    Write-Host ''
    Write-Host '  flask-new - Criar projeto Flask' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'flask-new' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Cria projeto Flask basico com estrutura pronta para uso.'
    Write-Host ''
    Write-Host '  Estrutura criada:' -ForegroundColor Yellow
    Write-Host '    projeto/' -ForegroundColor White
    Write-Host '    ├── app.py            ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Aplicacao Flask principal'
    Write-Host '    ├── requirements.txt  ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Dependencias [Flask, python-dotenv]'
    Write-Host '    ├── templates/        ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Templates HTML'
    Write-Host '    └── static/           ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Arquivos estaticos'
    Write-Host ''
    Write-Host '  Rotas incluidas:' -ForegroundColor Yellow
    Write-Host '    GET /       ' -ForegroundColor Green -NoNewline; Write-Host 'Retorna JSON de boas-vindas'
    Write-Host '    GET /health ' -ForegroundColor Green -NoNewline; Write-Host 'Health check da API'
    Write-Host ''
    Write-Host '  Para executar:' -ForegroundColor Yellow
    Write-Host '    cd projeto' -ForegroundColor White
    Write-Host '    pip install -r requirements.txt' -ForegroundColor White
    Write-Host '    python app.py' -ForegroundColor White
    Write-Host ''
}

function global:Show-FastapiNewHelp {
    Write-Host ''
    Write-Host '  fastapi-new - Criar projeto FastAPI' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'fastapi-new' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Cria projeto FastAPI moderno com estrutura escalavel.'
    Write-Host ''
    Write-Host '  Estrutura criada:' -ForegroundColor Yellow
    Write-Host '    projeto/' -ForegroundColor White
    Write-Host '    ├── main.py           ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Aplicacao FastAPI com CORS'
    Write-Host '    ├── requirements.txt  ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Dependencias [FastAPI, Uvicorn, Pydantic]'
    Write-Host '    └── app/' -ForegroundColor DarkGray
    Write-Host '        ├── __init__.py' -ForegroundColor DarkGray
    Write-Host '        ├── routers/      ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Modulos de rotas'
    Write-Host '        ├── models/       ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Modelos de dados'
    Write-Host '        └── schemas/      ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Schemas Pydantic'
    Write-Host ''
    Write-Host '  Rotas incluidas:' -ForegroundColor Yellow
    Write-Host '    GET /       ' -ForegroundColor Green -NoNewline; Write-Host 'Retorna JSON de boas-vindas'
    Write-Host '    GET /health ' -ForegroundColor Green -NoNewline; Write-Host 'Health check da API'
    Write-Host ''
    Write-Host '  Para executar:' -ForegroundColor Yellow
    Write-Host '    cd projeto' -ForegroundColor White
    Write-Host '    pip install -r requirements.txt' -ForegroundColor White
    Write-Host '    uvicorn main:app --reload' -ForegroundColor White
    Write-Host ''
    Write-Host '  Documentacao automatica:' -ForegroundColor Yellow
    Write-Host '    http://localhost:8000/docs      ' -ForegroundColor Green -NoNewline; Write-Host 'Swagger UI'
    Write-Host '    http://localhost:8000/redoc     ' -ForegroundColor Green -NoNewline; Write-Host 'ReDoc'
    Write-Host ''
}

function global:Show-MlEnvHelp {
    Write-Host ''
    Write-Host '  ml-env - Criar ambiente de Machine Learning' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'ml-env' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Cria ambiente virtual Python com bibliotecas essenciais de ML.'
    Write-Host ''
    Write-Host '  Pacotes instalados:' -ForegroundColor Yellow
    Write-Host '    # Ciencia de Dados' -ForegroundColor DarkGray
    Write-Host '    numpy, pandas' -ForegroundColor White
    Write-Host ''
    Write-Host '    # Machine Learning' -ForegroundColor DarkGray
    Write-Host '    scikit-learn' -ForegroundColor White
    Write-Host ''
    Write-Host '    # Visualizacao' -ForegroundColor DarkGray
    Write-Host '    matplotlib, seaborn' -ForegroundColor White
    Write-Host ''
    Write-Host '    # Deep Learning' -ForegroundColor DarkGray
    Write-Host '    tensorflow, keras, torch, torchvision' -ForegroundColor White
    Write-Host ''
    Write-Host '    # Notebooks' -ForegroundColor DarkGray
    Write-Host '    jupyter' -ForegroundColor White
    Write-Host ''
    Write-Host '  Aviso:' -ForegroundColor Yellow
    Write-Host '    Instalacao pode levar varios minutos e usar ~2GB de espaco.' -ForegroundColor White
    Write-Host ''
}

function global:Show-MlNotebookHelp {
    Write-Host ''
    Write-Host '  ml-notebook - Criar notebook de Machine Learning' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'ml-notebook' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Cria notebook Jupyter com template completo de ML.'
    Write-Host ''
    Write-Host '  Template inclui:' -ForegroundColor Yellow
    Write-Host '    # Imports' -ForegroundColor DarkGray
    Write-Host '    numpy, pandas, matplotlib, seaborn' -ForegroundColor White
    Write-Host '    sklearn [train_test_split, cross_val_score, StandardScaler]' -ForegroundColor White
    Write-Host '    sklearn.metrics [accuracy_score, classification_report, confusion_matrix]' -ForegroundColor White
    Write-Host ''
    Write-Host '    # Celulas prontas' -ForegroundColor DarkGray
    Write-Host '    - Carregamento de dados' -ForegroundColor White
    Write-Host '    - Preprocessamento [split treino/teste]' -ForegroundColor White
    Write-Host '    - Treinamento de modelo [RandomForest]' -ForegroundColor White
    Write-Host '    - Avaliacao [classification_report]' -ForegroundColor White
    Write-Host ''
    Write-Host '  Para usar:' -ForegroundColor Yellow
    Write-Host '    ml-notebook meu-projeto' -ForegroundColor Green
    Write-Host '    jupyter notebook meu-projeto.ipynb' -ForegroundColor Green
    Write-Host ''
}

function global:Show-PyLintHelp {
    Write-Host ''
    Write-Host '  py-lint - Linting de codigo Python' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'py-lint' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Executa ferramentas de linting para verificar qualidade do codigo.'
    Write-Host ''
    Write-Host '  Ferramentas executadas:' -ForegroundColor Yellow
    Write-Host '    flake8  ' -ForegroundColor Green -NoNewline; Write-Host 'Verifica estilo PEP 8 e erros'
    Write-Host '            ' -NoNewline; Write-Host 'Config: max-line-length=120, exclui venv/.venv' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '    black   ' -ForegroundColor Green -NoNewline; Write-Host 'Verifica formatacao [modo check]'
    Write-Host '            ' -NoNewline; Write-Host 'Nao modifica arquivos, apenas reporta' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '    isort   ' -ForegroundColor Green -NoNewline; Write-Host 'Verifica ordem de imports'
    Write-Host '            ' -NoNewline; Write-Host 'Modo check-only, exclui venv/.venv' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Instalacao automatica:' -ForegroundColor Yellow
    Write-Host '    Se nenhuma ferramenta estiver instalada, executa:' -ForegroundColor White
    Write-Host '    pip install flake8 black isort' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Para corrigir automaticamente:' -ForegroundColor Yellow
    Write-Host '    black .                    ' -ForegroundColor Green -NoNewline; Write-Host '# Formata codigo'
    Write-Host '    isort .                    ' -ForegroundColor Green -NoNewline; Write-Host '# Ordena imports'
    Write-Host ''
}

function global:Show-ApiTestHelp {
    Write-Host ''
    Write-Host '  api-test - Testar APIs HTTP' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'api-test' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Testa APIs fazendo requisicoes HTTP e exibindo resposta.'
    Write-Host ''
    Write-Host '  Parametros solicitados:' -ForegroundColor Yellow
    Write-Host '    URL     ' -ForegroundColor Green -NoNewline; Write-Host 'Endereco completo da API'
    Write-Host '    Metodo  ' -ForegroundColor Green -NoNewline; Write-Host 'GET, POST, PUT, DELETE [padrao: GET]'
    Write-Host ''
    Write-Host '  Exemplos:' -ForegroundColor Yellow
    Write-Host '    URL: https://api.github.com' -ForegroundColor White
    Write-Host '    Metodo: GET' -ForegroundColor White
    Write-Host ''
    Write-Host '    URL: http://localhost:8000/users' -ForegroundColor White
    Write-Host '    Metodo: POST' -ForegroundColor White
    Write-Host ''
    Write-Host '  Saida:' -ForegroundColor Yellow
    Write-Host '    - Status code [200, 404, 500, etc]' -ForegroundColor White
    Write-Host '    - Corpo da resposta [JSON formatado]' -ForegroundColor White
    Write-Host ''
    Write-Host '  Limitacoes:' -ForegroundColor Yellow
    Write-Host '    - Nao suporta headers customizados' -ForegroundColor White
    Write-Host '    - Nao suporta body em POST/PUT' -ForegroundColor White
    Write-Host '    - Para testes avancados, use: curl, httpie ou Postman' -ForegroundColor White
    Write-Host ''
}

function global:Show-NbNewHelp {
    Write-Host ''
    Write-Host '  nb-new - Criar notebook Jupyter' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'nb-new' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Cria notebook Jupyter com imports e configuracoes para analise de dados.'
    Write-Host ''
    Write-Host '  Template inclui:' -ForegroundColor Yellow
    Write-Host '    # Imports' -ForegroundColor DarkGray
    Write-Host '    import pandas as pd' -ForegroundColor White
    Write-Host '    import numpy as np' -ForegroundColor White
    Write-Host '    import matplotlib.pyplot as plt' -ForegroundColor White
    Write-Host '    import seaborn as sns' -ForegroundColor White
    Write-Host ''
    Write-Host '    # Configuracoes' -ForegroundColor DarkGray
    Write-Host '    plt.style.use("seaborn-v0_8")' -ForegroundColor White
    Write-Host '    pd.set_option("display.max_columns", None)' -ForegroundColor White
    Write-Host '    pd.set_option("display.max_rows", 100)' -ForegroundColor White
    Write-Host '    %matplotlib inline' -ForegroundColor White
    Write-Host ''
    Write-Host '    # Celula de exemplo' -ForegroundColor DarkGray
    Write-Host '    # df = pd.read_csv("data.csv")' -ForegroundColor White
    Write-Host '    # df.head()' -ForegroundColor White
    Write-Host ''
    Write-Host '  Para usar:' -ForegroundColor Yellow
    Write-Host '    nb-new analise-vendas' -ForegroundColor Green
    Write-Host '    jupyter notebook analise-vendas.ipynb' -ForegroundColor Green
    Write-Host ''
}

function global:Show-ScriptNewHelp {
    Write-Host ''
    Write-Host '  script-new - Criar script Python' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'script-new' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Cria script Python com estrutura profissional e argparse.'
    Write-Host ''
    Write-Host '  Template inclui:' -ForegroundColor Yellow
    Write-Host '    #!/usr/bin/env python3          ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Shebang'
    Write-Host '    # -*- coding: utf-8 -*-         ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Encoding'
    Write-Host '    """Docstring com metadados"""   ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Documentacao'
    Write-Host ''
    Write-Host '    import sys, argparse            ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Imports basicos'
    Write-Host '    from pathlib import Path        ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Manipulacao de paths'
    Write-Host ''
    Write-Host '    def main():                     ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Funcao principal'
    Write-Host '        parser = argparse...' -ForegroundColor DarkGray
    Write-Host '        parser.add_argument("--input", "-i")' -ForegroundColor DarkGray
    Write-Host '        parser.add_argument("--output", "-o")' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '    if __name__ == "__main__":      ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Entry point'
    Write-Host '        try: main()' -ForegroundColor DarkGray
    Write-Host '        except KeyboardInterrupt: ...' -ForegroundColor DarkGray
    Write-Host '        except Exception: ...' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Para executar:' -ForegroundColor Yellow
    Write-Host '    python meu-script.py --help' -ForegroundColor Green
    Write-Host '    python meu-script.py -i input.txt -o output.txt' -ForegroundColor Green
    Write-Host ''
}

function global:Show-StudyNewHelp {
    Write-Host ''
    Write-Host '  study-new - Criar pasta de estudo' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'study-new' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Cria pasta organizada para projetos de estudo.'
    Write-Host ''
    Write-Host '  Estrutura criada:' -ForegroundColor Yellow
    Write-Host '    estudo/' -ForegroundColor White
    Write-Host '    ├── notebooks/        ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Notebooks Jupyter'
    Write-Host '    ├── data/             ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Datasets e arquivos de dados'
    Write-Host '    ├── scripts/          ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Scripts Python auxiliares'
    Write-Host '    └── README.md         ' -ForegroundColor DarkGray -NoNewline; Write-Host 'Documentacao com template'
    Write-Host ''
    Write-Host '  README inclui:' -ForegroundColor Yellow
    Write-Host '    - Descricao do projeto' -ForegroundColor White
    Write-Host '    - Objetivos [checklist]' -ForegroundColor White
    Write-Host '    - Recursos [links para documentacao]' -ForegroundColor White
    Write-Host '    - Secao de notas' -ForegroundColor White
    Write-Host ''
    Write-Host '  Exemplo:' -ForegroundColor Yellow
    Write-Host '    study-new pandas-avancado' -ForegroundColor Green
    Write-Host '    cd pandas-avancado' -ForegroundColor Green
    Write-Host '    jupyter notebook' -ForegroundColor Green
    Write-Host ''
}

function global:Show-PyEncodeHelp {
    Write-Host ''
    Write-Host '  py-encode - Codificacao e decodificacao' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'py-encode' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Codifica e decodifica texto em varios formatos.'
    Write-Host ''
    Write-Host '  Opcoes disponiveis:' -ForegroundColor Yellow
    Write-Host '    [1] Base64 encode' -ForegroundColor Green
    Write-Host '        Converte texto para Base64' -ForegroundColor White
    Write-Host '        Ex: "Hello" -> "SGVsbG8="' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '    [2] Base64 decode' -ForegroundColor Green
    Write-Host '        Converte Base64 para texto' -ForegroundColor White
    Write-Host '        Ex: "SGVsbG8=" -> "Hello"' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '    [3] URL encode' -ForegroundColor Green
    Write-Host '        Codifica caracteres especiais para URL' -ForegroundColor White
    Write-Host '        Ex: "hello world" -> "hello%20world"' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '    [4] URL decode' -ForegroundColor Green
    Write-Host '        Decodifica URL encoded text' -ForegroundColor White
    Write-Host '        Ex: "hello%20world" -> "hello world"' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Casos de uso:' -ForegroundColor Yellow
    Write-Host '    - Codificar credenciais para APIs' -ForegroundColor White
    Write-Host '    - Decodificar tokens JWT' -ForegroundColor White
    Write-Host '    - Preparar parametros para URLs' -ForegroundColor White
    Write-Host ''
}

function global:Show-PyHashHelp {
    Write-Host ''
    Write-Host '  py-hash - Gerar hashes criptograficos' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'py-hash' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Gera hashes MD5 e SHA256 de texto ou arquivos.'
    Write-Host ''
    Write-Host '  Modos de operacao:' -ForegroundColor Yellow
    Write-Host '    1. Texto direto' -ForegroundColor Green
    Write-Host '       Digite o texto e gera hash' -ForegroundColor White
    Write-Host '       Ex: "minha-senha" -> MD5 e SHA256' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '    2. Arquivo' -ForegroundColor Green
    Write-Host '       Digite o caminho do arquivo e gera hash' -ForegroundColor White
    Write-Host '       Ex: "documento.pdf" -> MD5 e SHA256' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Algoritmos:' -ForegroundColor Yellow
    Write-Host '    MD5    ' -ForegroundColor Green -NoNewline; Write-Host '128 bits [rapido, nao seguro para senhas]'
    Write-Host '    SHA256 ' -ForegroundColor Green -NoNewline; Write-Host '256 bits (seguro, recomendado)'
    Write-Host ''
    Write-Host '  Casos de uso:' -ForegroundColor Yellow
    Write-Host '    - Verificar integridade de arquivos' -ForegroundColor White
    Write-Host '    - Comparar hashes de downloads' -ForegroundColor White
    Write-Host '    - Gerar hashes para testes' -ForegroundColor White
    Write-Host ''
    Write-Host '  Aviso:' -ForegroundColor Yellow
    Write-Host '    MD5 nao e seguro para senhas. Use bcrypt ou argon2.' -ForegroundColor White
    Write-Host ''
}

function global:Show-DeployCheckHelp {
    Write-Host ''
    Write-Host '  deploy-check - Verificar preparacao para deploy' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'deploy-check' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Verifica se projeto esta pronto para deploy em producao.'
    Write-Host ''
    Write-Host '  Verificacoes realizadas:' -ForegroundColor Yellow
    Write-Host '    [OK] Arquivo .env existe' -ForegroundColor Green
    Write-Host '         Necessario para variaveis de ambiente' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '    [OK] requirements.txt existe' -ForegroundColor Green
    Write-Host '         Necessario para instalar dependencias' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '    [OK] .gitignore existe' -ForegroundColor Green
    Write-Host '         Evita commit de arquivos sensiveis' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '    [OK] Migrations aplicadas [Django]' -ForegroundColor Green
    Write-Host '         Verifica se ha migrations pendentes' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Saida:' -ForegroundColor Yellow
    Write-Host '    - Lista de problemas encontrados [se houver]' -ForegroundColor White
    Write-Host '    - Mensagem de sucesso se tudo estiver OK' -ForegroundColor White
    Write-Host ''
    Write-Host '  Exemplo de saida com problemas:' -ForegroundColor Yellow
    Write-Host '    Problemas encontrados:' -ForegroundColor Red
    Write-Host '      - Arquivo .env nao encontrado' -ForegroundColor Yellow
    Write-Host '      - Migrations pendentes' -ForegroundColor Yellow
    Write-Host ''
}

function global:Show-ServeHelp {
    Write-Host ''
    Write-Host '  serve - Iniciar servidor de desenvolvimento' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'serve' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Detecta tipo de projeto e inicia servidor apropriado.'
    Write-Host ''
    Write-Host '  Deteccao automatica:' -ForegroundColor Yellow
    Write-Host '    manage.py       ' -ForegroundColor Green -NoNewline; Write-Host '-> Django [python manage.py runserver]'
    Write-Host '    package.json    ' -ForegroundColor Green -NoNewline; Write-Host '-> Node.js [npm run dev ou npm start]'
    Write-Host '    main.py         ' -ForegroundColor Green -NoNewline; Write-Host '-> FastAPI [uvicorn main:app --reload]'
    Write-Host '    app.py          ' -ForegroundColor Green -NoNewline; Write-Host '-> Flask [flask run]'
    Write-Host '    index.html      ' -ForegroundColor Green -NoNewline; Write-Host '-> HTML estatico [python -m http.server 8000]'
    Write-Host '    requirements.txt' -ForegroundColor Green -NoNewline; Write-Host '-> Python generico [python -m http.server 8000]'
    Write-Host ''
    Write-Host '  Portas padrao:' -ForegroundColor Yellow
    Write-Host '    Django:  8000' -ForegroundColor White
    Write-Host '    Flask:   5000' -ForegroundColor White
    Write-Host '    FastAPI: 8000' -ForegroundColor White
    Write-Host '    Node.js: definido em package.json' -ForegroundColor White
    Write-Host '    HTML:    8000' -ForegroundColor White
    Write-Host ''
    Write-Host '  Para parar:' -ForegroundColor Yellow
    Write-Host '    Pressione Ctrl+C no terminal' -ForegroundColor White
    Write-Host ''
}

function global:Show-DepsHelp {
    Write-Host ''
    Write-Host '  deps - Instalar dependencias' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 50)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Uso: ' -NoNewline -ForegroundColor White
    Write-Host 'deps' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Descricao:' -ForegroundColor Yellow
    Write-Host '    Detecta gerenciador de pacotes e instala dependencias.'
    Write-Host '    Ativa ambiente virtual automaticamente se existir.'
    Write-Host ''
    Write-Host '  Deteccao automatica:' -ForegroundColor Yellow
    Write-Host '    requirements.txt' -ForegroundColor Green -NoNewline; Write-Host ' -> pip install -r requirements.txt'
    Write-Host '    package.json    ' -ForegroundColor Green -NoNewline; Write-Host ' -> npm install'
    Write-Host '    Pipfile         ' -ForegroundColor Green -NoNewline; Write-Host ' -> pipenv install'
    Write-Host '    pyproject.toml  ' -ForegroundColor Green -NoNewline; Write-Host ' -> poetry install'
    Write-Host ''
    Write-Host '  Ambientes virtuais [Python]:' -ForegroundColor Yellow
    Write-Host '    Se existir venv/ ou .venv/, ativa automaticamente:' -ForegroundColor White
    Write-Host '      1. Verifica venv\Scripts\Activate.ps1' -ForegroundColor DarkGray
    Write-Host '      2. Verifica .venv\Scripts\Activate.ps1' -ForegroundColor DarkGray
    Write-Host '      3. Ativa o ambiente encontrado' -ForegroundColor DarkGray
    Write-Host '      4. Instala dependencias no ambiente ativo' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Exemplo:' -ForegroundColor Yellow
    Write-Host '    deps' -ForegroundColor Green
    Write-Host '    # Detecta: requirements.txt' -ForegroundColor DarkGray
    Write-Host '    # Detecta: venv/' -ForegroundColor DarkGray
    Write-Host '    # Ativando venv...' -ForegroundColor DarkGray
    Write-Host '    # Instalando dependencias Python...' -ForegroundColor DarkGray
    Write-Host ''
}

# ============================================================
#  GIT
# ============================================================

function global:Test-GitRepo {
    $gitDir = git rev-parse --git-dir 2>$null
    return ($null -ne $gitDir)
}

function global:Get-CurrentBranch {
    if (Test-GitRepo) {
        return git branch --show-current 2>$null
    }
    return $null
}

function global:Get-RemoteUrl {
    if (Test-GitRepo) {
        return git remote get-url origin 2>$null
    }
    return $null
}

function global:gs {
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        Write-Host 'Use ginit para criar um novo repositorio' -ForegroundColor Yellow
        return
    }
    git status
}

function global:ga {
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    git add .
    Write-Host 'Arquivos adicionados ao staging' -ForegroundColor Green
}

function global:gcom {
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    
    $staged = git diff --cached --name-only 2>$null
    if (-not $staged) {
        Write-Host 'Nenhum arquivo no staging. Use ga primeiro' -ForegroundColor Yellow
        return
    }
    
    Write-Host ''
    Write-Host '  Arquivos no staging:' -ForegroundColor Cyan
    $staged | ForEach-Object { Write-Host ('    ' + $_) -ForegroundColor White }
    Write-Host ''
    
    Write-Host '  Convencoes de commit:' -ForegroundColor Yellow
    Write-Host '    feat: nova funcionalidade' -ForegroundColor DarkGray
    Write-Host '    fix: correcao de bug' -ForegroundColor DarkGray
    Write-Host '    docs: documentacao' -ForegroundColor DarkGray
    Write-Host '    style: formatacao' -ForegroundColor DarkGray
    Write-Host '    refactor: refatoracao' -ForegroundColor DarkGray
    Write-Host ''
    
    $msg = Read-Host 'Mensagem do commit'
    if ($msg) {
        git commit -m $msg
    } else {
        Write-Host 'Commit cancelado' -ForegroundColor Yellow
    }
}

function global:gpush {
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    
    $branch = Get-CurrentBranch
    $remote = Get-RemoteUrl
    
    if (-not $remote) {
        Write-Host 'Nenhum remote configurado' -ForegroundColor Yellow
        $addRemote = Read-Host 'Deseja adicionar um remote? [s/N]'
        if ($addRemote -eq 's') {
            $url = Read-Host 'URL do repositorio remoto'
            if ($url) {
                git remote add origin $url
                $remote = $url
            } else {
                Write-Host 'Operacao cancelada' -ForegroundColor Yellow
                return
            }
        } else {
            Write-Host 'Push cancelado' -ForegroundColor Yellow
            return
        }
    }
    
    Write-Host ('Push para: ' + $remote) -ForegroundColor Cyan
    Write-Host ('Branch: ' + $branch) -ForegroundColor Cyan
    
    $tracking = git rev-parse --abbrev-ref ('@{upstream}') 2>$null
    if (-not $tracking) {
        Write-Host 'Configurando upstream...' -ForegroundColor Yellow
        git push -u origin $branch
    } else {
        git push
    }
}

function global:gpull {
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    
    $branch = Get-CurrentBranch
    $remote = Get-RemoteUrl
    
    if (-not $remote) {
        Write-Host 'Nenhum remote configurado' -ForegroundColor Yellow
        return
    }
    
    Write-Host ('Pull de: ' + $remote) -ForegroundColor Cyan
    Write-Host ('Branch: ' + $branch) -ForegroundColor Cyan
    
    $tracking = git rev-parse --abbrev-ref ('@{upstream}') 2>$null
    if (-not $tracking) {
        Write-Host 'Configurando upstream...' -ForegroundColor Yellow
        git pull -u origin $branch
    } else {
        git pull
    }
}

function global:glog {
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    git log --oneline --graph --decorate -20
}

function global:gb {
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    git branch
}

function global:gco {
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    
    $branches = git branch --format='%(refname:short)' 2>$null
    if (-not $branches) {
        Write-Host 'Nenhuma branch encontrada' -ForegroundColor Yellow
        return
    }
    
    $current = Get-CurrentBranch
    Write-Host ''
    Write-Host ('  Branch atual: ' + $current) -ForegroundColor Cyan
    Write-Host '  Branches disponiveis:' -ForegroundColor Cyan
    $i = 1
    $branchList = @($branches)
    foreach ($b in $branchList) {
        if ($b -eq $current) {
            Write-Host ('  [' + $i + '] ' + $b + ' *') -ForegroundColor Green
        } else {
            Write-Host ('  [' + $i + '] ' + $b)
        }
        $i++
    }
    Write-Host ''
    
    $choice = Read-Host '  Escolha o numero'
    if ($choice -match '^\d+$' -and [int]$choice -ge 1 -and [int]$choice -le $branchList.Count) {
        $selected = $branchList[[int]$choice - 1]
        if ($selected -eq $current) {
            Write-Host 'Ja esta nesta branch' -ForegroundColor Yellow
        } else {
            git checkout $selected
        }
    } else {
        Write-Host '  Opcao invalida' -ForegroundColor Red
    }
}

function global:gdiff {
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    git diff
}

function global:gnew {
    if (-not (Test-GitRepo)) {
        Write-Host 'Nao esta em um repositorio Git' -ForegroundColor Red
        return
    }
    
    $name = Read-Host 'Nome da nova branch'
    if (-not $name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    
    $branches = git branch --format='%(refname:short)' 2>$null
    $current = Get-CurrentBranch
    
    Write-Host ''
    Write-Host '  Criar a partir de:' -ForegroundColor Cyan
    Write-Host ('  [1] Branch atual: ' + $current) -ForegroundColor White
    Write-Host '  [2] main' -ForegroundColor White
    Write-Host '  [3] Outra branch' -ForegroundColor White
    Write-Host ''
    
    $choice = Read-Host '  Escolha'
    switch ($choice) {
        '1' {
            git checkout -b $name
        }
        '2' {
            git checkout main 2>$null
            if ($LASTEXITCODE -ne 0) {
                Write-Host 'Branch main nao existe, usando branch atual' -ForegroundColor Yellow
                git checkout -b $name
            } else {
                git checkout -b $name
            }
        }
        '3' {
            $baseBranch = Read-Host 'Nome da branch base'
            if ($baseBranch) {
                git checkout $baseBranch 2>$null
                if ($LASTEXITCODE -eq 0) {
                    git checkout -b $name
                } else {
                    Write-Host 'Branch base nao encontrada' -ForegroundColor Red
                }
            }
        }
        default {
            git checkout -b $name
        }
    }
}

function global:ginit {
    Write-Host ''
    Write-Host '  Inicializar Repositorio Git' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    
    if (Test-GitRepo) {
        Write-Host '  Ja existe um repositorio Git aqui' -ForegroundColor Yellow
        $reinit = Read-Host '  Deseja reinicializar? [s/N]'
        if ($reinit -ne 's') {
            Write-Host '  Cancelado' -ForegroundColor Yellow
            return
        }
    }
    
    $repoName = Read-Host 'Nome do repositorio [padrao: nome da pasta]'
    if (-not $repoName) {
        $repoName = Split-Path -Leaf (Get-Location)
    }
    
    $defaultBranch = Read-Host 'Branch padrao [main]'
    if (-not $defaultBranch) {
        $defaultBranch = 'main'
    }
    
    Write-Host ''
    Write-Host ('  Inicializando repositorio: ' + $repoName) -ForegroundColor Cyan
    Write-Host ('  Branch padrao: ' + $defaultBranch) -ForegroundColor Cyan
    Write-Host ''
    
    git init -b $defaultBranch
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host '  Repositorio criado!' -ForegroundColor Green
        
        $addRemote = Read-Host '  Adicionar remote origin? [s/N]'
        if ($addRemote -eq 's') {
            $url = Read-Host '  URL do repositorio remoto'
            if ($url) {
                git remote add origin $url
                Write-Host ('  Remote adicionado: ' + $url) -ForegroundColor Green
            }
        }
        
        $firstCommit = Read-Host '  Criar primeiro commit? [s/N]'
        if ($firstCommit -eq 's') {
            git add .
            $msg = Read-Host '  Mensagem do commit [Initial commit]'
            if (-not $msg) {
                $msg = 'Initial commit'
            }
            git commit -m $msg
            Write-Host '  Primeiro commit criado!' -ForegroundColor Green
            
            if ($addRemote -eq 's') {
                $pushNow = Read-Host '  Fazer push para origin? [s/N]'
                if ($pushNow -eq 's') {
                    git push -u origin $defaultBranch
                }
            }
        }
        
        Write-Host ''
        Write-Host '  Repositorio pronto!' -ForegroundColor Green
        Write-Host '  Use gs para ver o status' -ForegroundColor Yellow
    } else {
        Write-Host '  Erro ao criar repositorio' -ForegroundColor Red
    }
}

# ============================================================
#  DOCKER
# ============================================================

function global:Get-EnvVar {
    param([string]$VarName)
    if (Test-Path ".env") {
        $envContent = Get-Content ".env" -ErrorAction SilentlyContinue
        foreach ($line in $envContent) {
            if ($line -match "^$VarName=(.+)$") {
                return $matches[1].Trim('"').Trim("'")
            }
        }
    }
    return $null
}

function global:Get-ProjectType {
    if (Test-Path "manage.py") { return "django" }
    if (Test-Path "requirements.txt") { return "python" }
    if (Test-Path "package.json") { return "node" }
    if (Test-Path "pom.xml") { return "java" }
    if (Test-Path "go.mod") { return "go" }
    return "unknown"
}

function global:Get-VenvPath {
    if (Test-Path "venv") { return "venv" }
    if (Test-Path ".venv") { return ".venv" }
    return $null
}

function global:Get-PythonVersion {
    $venvPath = Get-VenvPath
    if ($venvPath) {
        $pythonExe = Join-Path $venvPath "Scripts\python.exe"
        if (Test-Path $pythonExe) {
            $version = & $pythonExe --version 2>&1
            if ($version -match "Python (\d+\.\d+)") {
                return $matches[1]
            }
        }
    }
    $python = Get-Command python -ErrorAction SilentlyContinue
    if ($python) {
        $version = python --version 2>&1
        if ($version -match "Python (\d+\.\d+)") {
            return $matches[1]
        }
    }
    return "3.11"
}

function global:dps { docker ps }
function global:dpsa { docker ps -a }
function global:dimg { docker images }
function global:dup { docker compose up -d }
function global:ddown { docker compose down }
function global:drestart { docker compose restart }
function global:dlogs { docker compose logs -f }

function global:dexec {
    $containers = docker ps --format '{{.Names}}' 2>$null
    if (-not $containers) {
        Write-Host 'Nenhum container ativo' -ForegroundColor Yellow
        return
    }
    Write-Host ''
    Write-Host '  Containers ativos:' -ForegroundColor Cyan
    $i = 1
    $containerList = @($containers)
    foreach ($c in $containerList) {
        Write-Host ('  [' + $i + '] ' + $c)
        $i++
    }
    Write-Host ''
    $choice = Read-Host '  Escolha o numero'
    if ($choice -match '^\d+$' -and [int]$choice -ge 1 -and [int]$choice -le $containerList.Count) {
        docker exec -it $containerList[[int]$choice - 1] /bin/sh
    } else {
        Write-Host '  Opcao invalida' -ForegroundColor Red
    }
}

function global:dclean {
    Write-Host 'Limpando containers parados...' -ForegroundColor Yellow
    docker container prune -f
    Write-Host 'Limpando imagens nao utilizadas...' -ForegroundColor Yellow
    docker image prune -f
    Write-Host 'Concluido' -ForegroundColor Green
}

function global:dinit {
    Write-Host ''
    Write-Host '  Gerar Arquivos Docker Personalizados' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 45)) -ForegroundColor DarkGray
    Write-Host ''
    
    $projectType = Get-ProjectType
    $appName = Get-EnvVar "APP_NAME"
    $appPort = Get-EnvVar "APP_PORT"
    $dbHost = Get-EnvVar "DB_HOST"
    $dbPort = Get-EnvVar "DB_PORT"
    $dbName = Get-EnvVar "DB_NAME"
    $dbUser = Get-EnvVar "DB_USER"
    $dbPassword = Get-EnvVar "DB_PASSWORD"
    $redisUrl = Get-EnvVar "REDIS_URL"
    
    if (-not $appName) {
        $appName = Read-Host 'Nome da aplicacao [meu-app]'
        if (-not $appName) { $appName = "meu-app" }
    } else {
        Write-Host ('  Nome detectado do .env: ' + $appName) -ForegroundColor Green
    }
    
    Write-Host ''
    Write-Host '  Tipo de projeto detectado:' -ForegroundColor Cyan
    switch ($projectType) {
        "django" { Write-Host '    Django (manage.py encontrado)' -ForegroundColor Green }
        "python" { Write-Host '    Python (requirements.txt encontrado)' -ForegroundColor Green }
        "node" { Write-Host '    Node.js (package.json encontrado)' -ForegroundColor Green }
        "java" { Write-Host '    Java (pom.xml encontrado)' -ForegroundColor Green }
        "go" { Write-Host '    Go (go.mod encontrado)' -ForegroundColor Green }
        default { Write-Host '    Tipo nao identificado' -ForegroundColor Yellow }
    }
    Write-Host ''
    
    if ($projectType -eq "django" -or $projectType -eq "python") {
        $pythonVersion = Get-PythonVersion
        Write-Host ('  Versao Python detectada: ' + $pythonVersion) -ForegroundColor Green
        
        if (-not $appPort) {
            $appPort = Read-Host 'Porta da aplicacao [8000]'
            if (-not $appPort) { $appPort = "8000" }
        } else {
            Write-Host ('  Porta detectada do .env: ' + $appPort) -ForegroundColor Green
        }
        
        $useDb = "n"
        if ($dbHost -or $dbName) {
            Write-Host ('  Banco de dados detectado no .env: ' + $dbName) -ForegroundColor Green
            $useDb = "s"
        } else {
            $useDb = Read-Host '  Incluir PostgreSQL? [s/N]'
            if ($useDb -eq "s") {
                $dbPort = Read-Host '    Porta do PostgreSQL [5432]'
                if (-not $dbPort) { $dbPort = "5432" }
                $dbName = Read-Host '    Nome do banco [app_db]'
                if (-not $dbName) { $dbName = "app_db" }
                $dbUser = Read-Host '    Usuario [postgres]'
                if (-not $dbUser) { $dbUser = "postgres" }
                $dbPassword = Read-Host '    Senha [postgres]'
                if (-not $dbPassword) { $dbPassword = "postgres" }
            }
        }
        
        $useRedis = "n"
        if ($redisUrl) {
            Write-Host ('  Redis detectado no .env: ' + $redisUrl) -ForegroundColor Green
            $useRedis = "s"
        } else {
            $useRedis = Read-Host '  Incluir Redis? [s/N]'
        }
        
        Write-Host ''
        Write-Host '  Gerando Dockerfile...' -ForegroundColor Cyan
        
        $dockerfile = @"
FROM python:$pythonVersion-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE $appPort

"@
        
        if ($projectType -eq "django") {
            $dockerfile += @"
CMD ["python", "manage.py", "runserver", "0.0.0.0:$appPort"]
"@
        } else {
            $dockerfile += @"
CMD ["python", "app.py"]
"@
        }
        
        $dockerfile | Out-File -FilePath "Dockerfile" -Encoding utf8
        Write-Host '  Dockerfile criado!' -ForegroundColor Green
        
        Write-Host '  Gerando docker-compose.yml...' -ForegroundColor Cyan
        
        $compose = @"
version: '3.8'

services:
  app:
    build: .
    container_name: $appName
    ports:
      - "$appPort`:$appPort"
    env_file:
      - .env
    volumes:
      - .:/app
    restart: unless-stopped
"@
        
        if ($useDb -eq "s") {
            $compose += @"

    depends_on:
      - db
"@
        }
        
        if ($useRedis -eq "s") {
            if ($useDb -eq "s") {
                $compose = $compose -replace "      - db", "      - db`n      - redis"
            } else {
                $compose += @"

    depends_on:
      - redis
"@
            }
        }
        
        if ($useDb -eq "s") {
            $compose += @"

  db:
    image: postgres:15-alpine
    container_name: $appName-db
    environment:
      POSTGRES_DB: $dbName
      POSTGRES_USER: $dbUser
      POSTGRES_PASSWORD: $dbPassword
    ports:
      - "$dbPort`:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    restart: unless-stopped
"@
        }
        
        if ($useRedis -eq "s") {
            $compose += @"

  redis:
    image: redis:7-alpine
    container_name: $appName-redis
    ports:
      - "6379:6379"
    restart: unless-stopped
"@
        }
        
        if ($useDb -eq "s") {
            $compose += @"

volumes:
  postgres_data:
"@
        }
        
        $compose | Out-File -FilePath "docker-compose.yml" -Encoding utf8
        Write-Host '  docker-compose.yml criado!' -ForegroundColor Green
        
        Write-Host '  Gerando .dockerignore...' -ForegroundColor Cyan
        $dockerignore = @"
.git
.gitignore
.env
.env.*
*.md
.vscode
.idea
__pycache__
*.pyc
*.pyo
*.pyd
.Python
venv/
.venv/
*.so
*.egg
*.egg-info/
dist/
build/
.pytest_cache/
.coverage
htmlcov/
"@
        $dockerignore | Out-File -FilePath ".dockerignore" -Encoding utf8
        Write-Host '  .dockerignore criado!' -ForegroundColor Green
        
    } elseif ($projectType -eq "node") {
        if (-not $appPort) {
            $appPort = Read-Host 'Porta da aplicacao [3000]'
            if (-not $appPort) { $appPort = "3000" }
        } else {
            Write-Host ('  Porta detectada do .env: ' + $appPort) -ForegroundColor Green
        }
        
        Write-Host ''
        Write-Host '  Gerando Dockerfile...' -ForegroundColor Cyan
        
        $dockerfile = @"
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./

RUN npm install

COPY . .

EXPOSE $appPort

CMD ["npm", "start"]
"@
        
        $dockerfile | Out-File -FilePath "Dockerfile" -Encoding utf8
        Write-Host '  Dockerfile criado!' -ForegroundColor Green
        
        Write-Host '  Gerando docker-compose.yml...' -ForegroundColor Cyan
        
        $compose = @"
version: '3.8'

services:
  app:
    build: .
    container_name: $appName
    ports:
      - "$appPort`:$appPort"
    env_file:
      - .env
    volumes:
      - .:/app
      - /app/node_modules
    restart: unless-stopped
"@
        
        $compose | Out-File -FilePath "docker-compose.yml" -Encoding utf8
        Write-Host '  docker-compose.yml criado!' -ForegroundColor Green
        
        Write-Host '  Gerando .dockerignore...' -ForegroundColor Cyan
        $dockerignore = @"
node_modules
npm-debug.log
.git
.gitignore
.env
.env.*
*.md
.vscode
.idea
coverage/
dist/
"@
        $dockerignore | Out-File -FilePath ".dockerignore" -Encoding utf8
        Write-Host '  .dockerignore criado!' -ForegroundColor Green
        
    } else {
        Write-Host '  Tipo de projeto nao suportado para geracao automatica' -ForegroundColor Yellow
        Write-Host '  Use dinit-custom para criar arquivos personalizados' -ForegroundColor Yellow
        return
    }
    
    Write-Host ''
    Write-Host '  Arquivos Docker criados com sucesso!' -ForegroundColor Green
    Write-Host ''
    Write-Host '  Proximos passos:' -ForegroundColor Cyan
    Write-Host '    dup        - Iniciar containers' -ForegroundColor White
    Write-Host '    dlogs      - Ver logs' -ForegroundColor White
    Write-Host '    ddown      - Parar containers' -ForegroundColor White
    Write-Host ''
}

# ============================================================
#  .ENV
# ============================================================

function global:env-new {
    $template = @"
# ===========================
# Configuracao da Aplicacao
# ===========================
APP_NAME=meu-app
APP_ENV=development
APP_DEBUG=true
APP_PORT=8000

# ===========================
# Banco de Dados
# ===========================
DB_HOST=localhost
DB_PORT=5432
DB_NAME=meu_banco
DB_USER=usuario
DB_PASSWORD=senha

# ===========================
# Autenticacao
# ===========================
SECRET_KEY=altere-esta-chave
JWT_SECRET=altere-esta-chave

# ===========================
# Servicos Externos
# ===========================
API_KEY=sua-api-key
REDIS_URL=redis://localhost:6379
"@

    if (Test-Path ".env") {
        $overwrite = Read-Host '.env ja existe. Sobrescrever? (s/N)'
        if ($overwrite -ne 's' -and $overwrite -ne 'S') {
            Write-Host 'Cancelado' -ForegroundColor Yellow
            return
        }
    }
    $template | Out-File -FilePath ".env" -Encoding utf8
    Write-Host '.env criado com sucesso!' -ForegroundColor Green
}

function global:env-edit {
    if (-not (Test-Path ".env")) {
        Write-Host '.env nao encontrado. Use env-new para criar' -ForegroundColor Yellow
        return
    }
    $editor = $env:EDITOR
    if (-not $editor) { $editor = 'notepad' }
    & $editor ".env"
}

function global:env-show {
    if (-not (Test-Path ".env")) {
        Write-Host '.env nao encontrado' -ForegroundColor Yellow
        return
    }
    Get-Content ".env" | ForEach-Object {
        if ($_ -match '^(.+?)=(.+)$' -and $Matches[1] -match '(PASSWORD|SECRET|KEY|TOKEN)$') {
            ($Matches[1] + '=********')
        } else {
            $_
        }
    }
}

function global:env-copy {
    if (-not (Test-Path ".env.example")) {
        Write-Host '.env.example nao encontrado' -ForegroundColor Yellow
        return
    }
    Copy-Item ".env.example" ".env" -Force
    Write-Host '.env copiado de .env.example' -ForegroundColor Green
}

# ============================================================
#  DEV
# ============================================================

function global:serve {
    if (Test-Path "manage.py") {
        Write-Host 'Detectado: Django' -ForegroundColor Cyan
        python manage.py runserver
    } elseif (Test-Path "package.json") {
        $pkg = Get-Content "package.json" -Raw | ConvertFrom-Json
        if ($pkg.scripts.dev) {
            Write-Host 'Detectado: Node.js (npm run dev)' -ForegroundColor Cyan
            npm run dev
        } elseif ($pkg.scripts.start) {
            Write-Host 'Detectado: Node.js (npm start)' -ForegroundColor Cyan
            npm start
        } else {
            Write-Host 'Nenhum script dev/start encontrado' -ForegroundColor Yellow
        }
    } elseif (Test-Path "main.py") {
        Write-Host 'Detectado: FastAPI/Uvicorn' -ForegroundColor Cyan
        uvicorn main:app --reload
    } elseif (Test-Path "app.py") {
        Write-Host 'Detectado: Flask' -ForegroundColor Cyan
        flask run
    } elseif (Test-Path "index.html") {
        Write-Host 'Detectado: HTML estatico' -ForegroundColor Cyan
        python -m http.server 8000
    } elseif (Test-Path "requirements.txt") {
        Write-Host 'Detectado: Python (sem framework)' -ForegroundColor Cyan
        python -m http.server 8000
    } else {
        Write-Host 'Tipo de projeto nao identificado' -ForegroundColor Yellow
    }
}

function global:deps {
    if (Test-Path "requirements.txt") {
        Write-Host 'Instalando dependencias Python...' -ForegroundColor Cyan
        Enable-Venv | Out-Null
        pip install -r requirements.txt
    } elseif (Test-Path "package.json") {
        Write-Host 'Instalando dependencias Node.js...' -ForegroundColor Cyan
        npm install
    } elseif (Test-Path "Pipfile") {
        Write-Host 'Instalando com pipenv...' -ForegroundColor Cyan
        pipenv install
    } elseif (Test-Path "pyproject.toml") {
        Write-Host 'Instalando com poetry...' -ForegroundColor Cyan
        poetry install
    } else {
        Write-Host 'Nenhum gerenciador de dependencias detectado' -ForegroundColor Yellow
    }
}

function global:mkproj {
    $name = Read-Host 'Nome do projeto (Enter para criar na pasta atual)'
    if (-not $name) {
        $basePath = '.'
        $displayName = (Get-Location | Split-Path -Leaf)
        Write-Host ('Criando estrutura na pasta atual: ' + $displayName) -ForegroundColor Cyan
    } else {
        $basePath = $name
        $displayName = $name
        New-Item -ItemType Directory -Path $name -Force | Out-Null
    }
    New-Item -ItemType Directory -Path ($basePath + '\src') -Force | Out-Null
    New-Item -ItemType Directory -Path ($basePath + '\tests') -Force | Out-Null
    New-Item -ItemType Directory -Path ($basePath + '\docs') -Force | Out-Null
    New-Item -ItemType File -Path ($basePath + '\README.md') -Force | Out-Null
    $gitignoreTemplate = @"
# ===========================
# Python
# ===========================
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg
MANIFEST

# ===========================
# Virtual Environments
# ===========================
venv/
.venv/
ENV/
env/
.env

# ===========================
# Node.js
# ===========================
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*
pnpm-debug.log*
.npm
.yarn

# ===========================
# Docker
# ===========================
docker-compose.override.yml
.dockerignore

# ===========================
# IDEs e Editores
# ===========================
.vscode/
.idea/
*.swp
*.swo
*~
.DS_Store
Thumbs.db

# ===========================
# Logs e Databases
# ===========================
*.log
*.sqlite
*.sqlite3

# ===========================
# Arquivos de Ambiente
# ===========================
.env
.env.local
.env.*.local

# ===========================
# Build e Cache
# ===========================
.cache/
.temp/
.tmp/
*.pyc
*.pyo
*.pyd
.Python
pip-log.txt
pip-delete-this-directory.txt
.tox/
.coverage
.coverage.*
.cache
nosetests.xml
coverage.xml
*.cover
*.py,cover
.hypothesis/
.pytest_cache/
cover/
"@
    $gitignoreTemplate | Out-File -FilePath ($basePath + '\.gitignore') -Encoding utf8
    $envTemplate = @"
# ===========================
# Configuracao da Aplicacao
# ===========================
APP_NAME=meu-app
APP_ENV=development
APP_DEBUG=true
APP_PORT=8000

# ===========================
# Banco de Dados
# ===========================
DB_HOST=localhost
DB_PORT=5432
DB_NAME=meu_banco
DB_USER=usuario
DB_PASSWORD=senha

# ===========================
# Autenticacao
# ===========================
SECRET_KEY=altere-esta-chave
JWT_SECRET=altere-esta-chave

# ===========================
# Servicos Externos
# ===========================
API_KEY=sua-api-key
REDIS_URL=redis://localhost:6379
"@
    $envTemplate | Out-File -FilePath ($basePath + '\.env.example') -Encoding utf8
    $docker = Read-Host 'Incluir suporte Docker? (s/N)'
    if ($docker -eq 's' -or $docker -eq 'S') {
        $dockerfileTemplate = @"
FROM python:3.11-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

CMD ["python", "app.py"]
"@
        $dockerfileTemplate | Out-File -FilePath ($basePath + '\Dockerfile') -Encoding utf8
        $composeTemplate = @"
version: '3.8'

services:
  app:
    build: .
    ports:
      - "8000:8000"
    env_file:
      - .env
    volumes:
      - .:/app
    restart: unless-stopped
    depends_on:
      - db
      - redis

  db:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: meu_banco
      POSTGRES_USER: usuario
      POSTGRES_PASSWORD: senha
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    restart: unless-stopped

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    restart: unless-stopped

volumes:
  postgres_data:
"@
        $composeTemplate | Out-File -FilePath ($basePath + '\docker-compose.yml') -Encoding utf8
        Write-Host ('Projeto [' + $displayName + '] criado:') -ForegroundColor Green
        Write-Host ('  ' + $displayName + '/')
        Write-Host '  ├── src/'
        Write-Host '  ├── tests/'
        Write-Host '  ├── docs/'
        Write-Host '  ├── README.md'
        Write-Host '  ├── .gitignore'
        Write-Host '  ├── .env.example'
        Write-Host '  ├── Dockerfile'
        Write-Host '  └── docker-compose.yml'
    } else {
        Write-Host ('Projeto [' + $displayName + '] criado:') -ForegroundColor Green
        Write-Host ('  ' + $displayName + '/')
        Write-Host '  ├── src/'
        Write-Host '  ├── tests/'
        Write-Host '  ├── docs/'
        Write-Host '  ├── README.md'
        Write-Host '  ├── .gitignore'
        Write-Host '  └── .env.example'
    }
}

function global:pyvenv {
    if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
        Write-Host 'Python nao encontrado' -ForegroundColor Red
        return
    }
    if (-not (Test-Path "venv")) {
        Write-Host 'Criando virtualenv...' -ForegroundColor Cyan
        python -m venv venv
    }
    Write-Host 'Ativando virtualenv...' -ForegroundColor Green
    & '.\venv\Scripts\Activate.ps1'
}

function global:port {
    $p = Read-Host 'Numero da porta'
    if ($p -match '^\d+$') {
        netstat -ano | Select-String (':' + $p + '\s')
    } else {
        Write-Host 'Porta invalida' -ForegroundColor Red
    }
}

# ============================================================
#  SISTEMA
# ============================================================

function global:myip {
    Write-Host ''
    Write-Host '  IP Local:' -ForegroundColor Cyan -NoNewline
    $local = (Get-NetIPAddress -AddressFamily IPv4 |
        Where-Object { $_.InterfaceAlias -notmatch 'Loopback' -and $_.IPAddress -ne '127.0.0.1' } |
        Select-Object -First 1).IPAddress
    Write-Host ('  ' + $local)

    Write-Host '  IP Publico:' -ForegroundColor Cyan -NoNewline
    try {
        $public = (Invoke-WebRequest -Uri "https://api.ipify.org" -UseBasicParsing -TimeoutSec 5).Content
        Write-Host (' ' + $public)
    } catch {
        Write-Host '  [nao foi possivel obter]' -ForegroundColor Yellow
    }
    Write-Host ''
}

function global:flush-dns {
    Write-Host 'Limpando cache DNS...' -ForegroundColor Yellow
    ipconfig /flushdns
}

function global:sysinfo {
    Write-Host ''
    Write-Host '  Informacoes do Sistema' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''

    $os = Get-CimInstance Win32_OperatingSystem
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $ram = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
    $ramFree = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
    $ramUsed = [math]::Round($ram - $ramFree, 2)

    Write-Host ('  OS:     ' + $os.Caption + ' ' + $os.Version)
    Write-Host ('  CPU:    ' + $cpu.Name)
    Write-Host ('  RAM:    ' + [string]$ramUsed + 'GB / ' + [string]$ram + 'GB (livre: ' + [string]$ramFree + 'GB)')

    Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
        $total = [math]::Round($_.Size / 1GB, 1)
        $free = [math]::Round($_.FreeSpace / 1GB, 1)
        $used = [math]::Round($total - $free, 1)
        Write-Host ('  Disco ' + $_.DeviceID + ' ') -ForegroundColor White -NoNewline
        Write-Host ([string]$used + 'GB / ' + [string]$total + 'GB (livre: ' + [string]$free + 'GB)')
    }
    Write-Host ''
}

function global:recycle {
    Write-Host 'Limpando lixeira...' -ForegroundColor Yellow
    Clear-RecycleBin -Force -ErrorAction SilentlyContinue
    Write-Host 'Lixeira limpa' -ForegroundColor Green
}

function global:path-edit {
    Write-Host ''
    Write-Host '  PATH do usuario:' -ForegroundColor Cyan
    $env:PATH -split ';' | Where-Object { $_ } | ForEach-Object { Write-Host ('  ' + $_) }
    Write-Host ''
    $open = Read-Host '  Abrir editor de variaveis do Windows? (s/N)'
    if ($open -eq 's' -or $open -eq 'S') {
        Start-Process rundll32.exe -ArgumentList 'sysdm.cpl,EditEnvironmentVariables'
    }
}

# ============================================================
#  WEB DEV
# ============================================================

function global:dj-start {
    $name = Read-Host 'Nome do projeto Django'
    if (-not $name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    Write-Host 'Criando projeto Django...' -ForegroundColor Cyan
    django-admin startproject $name
    Set-Location $name
    Write-Host 'Criando estrutura de apps...' -ForegroundColor Cyan
    New-Item -ItemType Directory -Path 'apps' -Force | Out-Null
    New-Item -ItemType File -Path 'apps\__init__.py' -Force | Out-Null
    New-Item -ItemType Directory -Path 'static' -Force | Out-Null
    New-Item -ItemType Directory -Path 'templates' -Force | Out-Null
    New-Item -ItemType Directory -Path 'media' -Force | Out-Null
    Write-Host ('Projeto Django [' + $name + '] criado com sucesso!') -ForegroundColor Green
}

function global:dj-app {
    $name = Read-Host 'Nome do app Django'
    if (-not $name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    Write-Host 'Criando app Django...' -ForegroundColor Cyan
    python manage.py startapp $name
    Set-Location $name
    New-Item -ItemType Directory -Path 'templates' -Force | Out-Null
    New-Item -ItemType Directory -Path ($name + '\templates') -Force | Out-Null
    New-Item -ItemType Directory -Path 'urls' -Force | Out-Null
    New-Item -ItemType File -Path 'urls\__init__.py' -Force | Out-Null
    Set-Location ..
    Write-Host ('App Django [' + $name + '] criado com sucesso!') -ForegroundColor Green
}

function global:flask-new {
    $name = Read-Host 'Nome do projeto Flask'
    if (-not $name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    New-Item -ItemType Directory -Path $name -Force | Out-Null
    Set-Location $name
    $appTemplate = @"
from flask import Flask, jsonify

app = Flask(__name__)

@app.route('/')
def index():
    return jsonify({'message': 'Hello, Flask!'})

@app.route('/health')
def health():
    return jsonify({'status': 'ok'})

if __name__ == '__main__':
    app.run(debug=True, port=5000)
"@
    $appTemplate | Out-File -FilePath 'app.py' -Encoding utf8
    $reqTemplate = @"
Flask==3.0.0
python-dotenv==1.0.0
"@
    $reqTemplate | Out-File -FilePath 'requirements.txt' -Encoding utf8
    New-Item -ItemType Directory -Path 'templates' -Force | Out-Null
    New-Item -ItemType Directory -Path 'static' -Force | Out-Null
    Write-Host ('Projeto Flask [' + $name + '] criado!') -ForegroundColor Green
    Set-Location ..
}

function global:fastapi-new {
    $name = Read-Host 'Nome do projeto FastAPI'
    if (-not $name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    New-Item -ItemType Directory -Path $name -Force | Out-Null
    Set-Location $name
    $mainTemplate = @"
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title='My API', version='1.0.0')

app.add_middleware(
    CORSMiddleware,
    allow_origins=['*'],
    allow_credentials=True,
    allow_methods=['*'],
    allow_headers=['*'],
)

@app.get('/')
async def root():
    return {'message': 'Hello, FastAPI!'}

@app.get('/health')
async def health():
    return {'status': 'ok'}
"@
    $mainTemplate | Out-File -FilePath 'main.py' -Encoding utf8
    $reqTemplate = @"
fastapi==0.104.1
uvicorn[standard]==0.24.0
python-dotenv==1.0.0
pydantic==2.5.0
"@
    $reqTemplate | Out-File -FilePath 'requirements.txt' -Encoding utf8
    New-Item -ItemType Directory -Path 'app' -Force | Out-Null
    New-Item -ItemType Directory -Path 'app\routers' -Force | Out-Null
    New-Item -ItemType Directory -Path 'app\models' -Force | Out-Null
    New-Item -ItemType Directory -Path 'app\schemas' -Force | Out-Null
    New-Item -ItemType File -Path 'app\__init__.py' -Force | Out-Null
    Write-Host ('Projeto FastAPI [' + $name + '] criado!') -ForegroundColor Green
    Set-Location ..
}

function global:api-test {
    $url = Read-Host 'URL da API'
    if (-not $url) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    $method = Read-Host 'Metodo (GET/POST/PUT/DELETE) [GET]'
    if (-not $method) { $method = 'GET' }
    Write-Host ('Testando ' + $method + ' ' + $url + '...') -ForegroundColor Cyan
    try {
        $response = Invoke-WebRequest -Uri $url -Method $method -UseBasicParsing
        Write-Host ('Status: ' + $response.StatusCode) -ForegroundColor Green
        Write-Host 'Response:' -ForegroundColor White
        $response.Content
    } catch {
        Write-Host ('Erro: ' + $_.Exception.Message) -ForegroundColor Red
    }
}

# ============================================================
#  DATA SCIENCE
# ============================================================

function global:jup {
    Write-Host 'Iniciando Jupyter...' -ForegroundColor Cyan
    Enable-Venv | Out-Null
    if (Get-Command jupyter -ErrorAction SilentlyContinue) {
        jupyter notebook
    } else {
        Write-Host 'Jupyter nao encontrado. Instalando...' -ForegroundColor Yellow
        pip install jupyter
        jupyter notebook
    }
}

function global:nb-new {
    $name = Read-Host 'Nome do notebook (sem .ipynb)'
    if (-not $name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    $nbTemplate = @"
{
 "cells": [
  {
   "cell_type": "markdown",
   "metadata": {},
   "source": [
    "# $name\\n",
    "\\n",
    "Analise de dados"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "import pandas as pd\\n",
    "import numpy as np\\n",
    "import matplotlib.pyplot as plt\\n",
    "import seaborn as sns\\n",
    "\\n",
    "plt.style.use('seaborn-v0_8')\\n",
    "pd.set_option('display.max_columns', None)\\n",
    "pd.set_option('display.max_rows', 100)\\n",
    "\\n",
    "%matplotlib inline"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "# Carregar dados\\n",
    "# df = pd.read_csv('data.csv')\\n",
    "# df.head()"
   ]
  }
 ],
 "metadata": {
  "kernelspec": {
   "display_name": "Python 3",
   "language": "python",
   "name": "python3"
  },
  "language_info": {
   "name": "python",
   "version": "3.11.0"
  }
 },
 "nbformat": 4,
 "nbformat_minor": 4
}
"@
    $nbTemplate | Out-File -FilePath ($name + '.ipynb') -Encoding utf8
    Write-Host ('Notebook [' + $name + '.ipynb] criado!') -ForegroundColor Green
}

function global:csv-view {
    $file = Read-Host 'Caminho do arquivo CSV'
    if (-not $file -or -not (Test-Path $file)) {
        Write-Host 'Arquivo nao encontrado' -ForegroundColor Red
        return
    }
    Write-Host ('Visualizando ' + $file + '...') -ForegroundColor Cyan
    python -c "import pandas as pd; df = pd.read_csv('$file'); print(df.head(10).to_string())"
}

function global:data-check {
    $file = Read-Host 'Caminho do arquivo CSV'
    if (-not $file -or -not (Test-Path $file)) {
        Write-Host 'Arquivo nao encontrado' -ForegroundColor Red
        return
    }
    Write-Host ('Analisando ' + $file + '...') -ForegroundColor Cyan
    python -c "import pandas as pd; df = pd.read_csv('$file'); print('Shape:', df.shape); print('\nDtypes:'); print(df.dtypes); print('\nNulls:'); print(df.isnull().sum()); print('\nDescribe:'); print(df.describe())"
}

# ============================================================
#  AUTOMACAO
# ============================================================

function global:script-new {
    $name = Read-Host 'Nome do script (sem .py)'
    if (-not $name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    $scriptTemplate = @"
#!/usr/bin/env python3
# -*- coding: utf-8 -*-
'''
$name
Descricao: 
Autor: 
Data: $(Get-Date -Format 'yyyy-MM-dd')
'''

import sys
import argparse
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description='$name')
    parser.add_argument('--input', '-i', help='Arquivo de entrada')
    parser.add_argument('--output', '-o', help='Arquivo de saida')
    args = parser.parse_args()
    
    print('Iniciando $name...')
    
    # Seu codigo aqui
    
    print('Concluido!')


if __name__ == '__main__':
    try:
        main()
    except KeyboardInterrupt:
        print('\\nInterrompido pelo usuario')
        sys.exit(1)
    except Exception as e:
        print(f'Erro: {e}')
        sys.exit(1)
"@
    $scriptTemplate | Out-File -FilePath ($name + '.py') -Encoding utf8
    Write-Host ('Script [' + $name + '.py] criado!') -ForegroundColor Green
}

function global:py-run {
    $file = Read-Host 'Nome do script Python'
    if (-not $file) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    if (-not (Test-Path $file)) {
        Write-Host 'Arquivo nao encontrado' -ForegroundColor Red
        return
    }
    Write-Host ('Executando ' + $file + '...') -ForegroundColor Cyan
    try {
        python $file
    } catch {
        Write-Host ('Erro ao executar: ' + $_.Exception.Message) -ForegroundColor Red
    }
}

function global:py-lint {
    Write-Host 'Executando linting...' -ForegroundColor Cyan
    Enable-Venv | Out-Null
    if (Get-Command flake8 -ErrorAction SilentlyContinue) {
        Write-Host 'flake8:' -ForegroundColor Yellow
        flake8 . --max-line-length=120 --exclude=venv,.venv
    }
    if (Get-Command black -ErrorAction SilentlyContinue) {
        Write-Host 'black (check):' -ForegroundColor Yellow
        black --check . --exclude='(venv|\.venv)'
    }
    if (Get-Command isort -ErrorAction SilentlyContinue) {
        Write-Host 'isort (check):' -ForegroundColor Yellow
        isort --check-only . --skip venv --skip .venv
    }
    if (-not (Get-Command flake8 -ErrorAction SilentlyContinue) -and 
        -not (Get-Command black -ErrorAction SilentlyContinue) -and 
        -not (Get-Command isort -ErrorAction SilentlyContinue)) {
        Write-Host 'Nenhum linter encontrado. Instalando...' -ForegroundColor Yellow
        pip install flake8 black isort
        Write-Host 'Execute py-lint novamente' -ForegroundColor Green
    }
}

# ============================================================
#  MACHINE LEARNING
# ============================================================

function global:ml-env {
    Write-Host 'Criando ambiente de Machine Learning...' -ForegroundColor Cyan
    if (Test-Path ".venv\Scripts\Activate.ps1") {
        Write-Host 'Usando .venv existente...' -ForegroundColor Green
        & ".\.venv\Scripts\Activate.ps1"
    } elseif (Test-Path "venv\Scripts\Activate.ps1") {
        Write-Host 'Usando venv existente...' -ForegroundColor Green
        & ".\venv\Scripts\Activate.ps1"
    } else {
        Write-Host 'Criando novo venv...' -ForegroundColor Cyan
        python -m venv venv
        & ".\venv\Scripts\Activate.ps1"
    }
    Write-Host 'Instalando pacotes de ML...' -ForegroundColor Cyan
    pip install numpy pandas scikit-learn matplotlib seaborn jupyter tensorflow keras torch torchvision
    Write-Host 'Ambiente ML pronto!' -ForegroundColor Green
}

function global:ml-notebook {
    $name = Read-Host 'Nome do notebook ML (sem .ipynb)'
    if (-not $name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    $nbTemplate = @"
{
 "cells": [
  {
   "cell_type": "markdown",
   "metadata": {},
   "source": [
    "# $name\\n",
    "\\n",
    "Projeto de Machine Learning"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "import numpy as np\\n",
    "import pandas as pd\\n",
    "import matplotlib.pyplot as plt\\n",
    "import seaborn as sns\\n",
    "from sklearn.model_selection import train_test_split, cross_val_score\\n",
    "from sklearn.preprocessing import StandardScaler\\n",
    "from sklearn.metrics import accuracy_score, classification_report, confusion_matrix\\n",
    "\\n",
    "plt.style.use('seaborn-v0_8')\\n",
    "pd.set_option('display.max_columns', None)\\n",
    "\\n",
    "%matplotlib inline"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "# Carregar dados\\n",
    "# df = pd.read_csv('data.csv')\\n",
    "# df.head()"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "# Preprocessamento\\n",
    "# X = df.drop('target', axis=1)\\n",
    "# y = df['target']\\n",
    "# X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "# Treinar modelo\\n",
    "# from sklearn.ensemble import RandomForestClassifier\\n",
    "# model = RandomForestClassifier()\\n",
    "# model.fit(X_train, y_train)"
   ]
  },
  {
   "cell_type": "code",
   "execution_count": null,
   "metadata": {},
   "outputs": [],
   "source": [
    "# Avaliar modelo\\n",
    "# y_pred = model.predict(X_test)\\n",
    "# print(classification_report(y_test, y_pred))"
   ]
  }
 ],
 "metadata": {
  "kernelspec": {
   "display_name": "Python 3",
   "language": "python",
   "name": "python3"
  },
  "language_info": {
   "name": "python",
   "version": "3.11.0"
  }
 },
 "nbformat": 4,
 "nbformat_minor": 4
}
"@
    $nbTemplate | Out-File -FilePath ($name + '.ipynb') -Encoding utf8
    Write-Host ('Notebook ML [' + $name + '.ipynb] criado!') -ForegroundColor Green
}

# ============================================================
#  DEVOPS
# ============================================================

function global:req-gen {
    Write-Host 'Gerando requirements.txt...' -ForegroundColor Cyan
    pip freeze > requirements.txt
    Write-Host 'requirements.txt gerado!' -ForegroundColor Green
}

function global:req-freeze {
    Write-Host 'Congelando dependencias...' -ForegroundColor Cyan
    pip freeze > requirements.txt
    Write-Host 'Dependencias congeladas em requirements.txt' -ForegroundColor Green
}

function global:deploy-check {
    Write-Host 'Verificando projeto para deploy...' -ForegroundColor Cyan
    $issues = @()
    
    if (-not (Test-Path '.env')) {
        $issues += 'Arquivo .env nao encontrado'
    }
    
    if (Test-Path 'manage.py') {
        $migrations = python manage.py showmigrations 2>&1
        if ($migrations -match '\[ \]') {
            $issues += 'Migrations pendentes'
        }
    }
    
    if (-not (Test-Path 'requirements.txt')) {
        $issues += 'requirements.txt nao encontrado'
    }
    
    if (-not (Test-Path '.gitignore')) {
        $issues += '.gitignore nao encontrado'
    }
    
    if ($issues.Count -eq 0) {
        Write-Host 'Projeto pronto para deploy!' -ForegroundColor Green
    } else {
        Write-Host 'Problemas encontrados:' -ForegroundColor Red
        foreach ($issue in $issues) {
            Write-Host ('  - ' + $issue) -ForegroundColor Yellow
        }
    }
}

function global:gh-init {
    Write-Host 'Inicializando repositorio Git...' -ForegroundColor Cyan
    git init
    git add .
    git commit -m 'Initial commit'
    Write-Host 'Repositorio Git inicializado!' -ForegroundColor Green
    $remote = Read-Host 'URL do repositorio remoto (Enter para pular)'
    if ($remote) {
        git remote add origin $remote
        Write-Host 'Remote adicionado: ' + $remote -ForegroundColor Green
    }
}

# ============================================================
#  ESTUDO
# ============================================================

function global:study-new {
    $name = Read-Host 'Nome da pasta de estudo'
    if (-not $name) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    New-Item -ItemType Directory -Path $name -Force | Out-Null
    Set-Location $name
    New-Item -ItemType Directory -Path 'notebooks' -Force | Out-Null
    New-Item -ItemType Directory -Path 'data' -Force | Out-Null
    New-Item -ItemType Directory -Path 'scripts' -Force | Out-Null
    $readmeTemplate = @"
# $name

## Descricao
Projeto de estudo sobre: 

## Objetivos
- [ ] Objetivo 1
- [ ] Objetivo 2

## Recursos
- [Documentacao Python](https://docs.python.org/3/)
- [Real Python](https://realpython.com/)

## Notas
Adicione suas notas aqui
"@
    $readmeTemplate | Out-File -FilePath 'README.md' -Encoding utf8
    Write-Host ('Pasta de estudo [' + $name + '] criada!') -ForegroundColor Green
    Set-Location ..
}

function global:py-version {
    Write-Host ''
    Write-Host '  Informacoes Python' -ForegroundColor Cyan
    Write-Host ('  ' + ('=' * 40)) -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  Versao Python:' -ForegroundColor White -NoNewline
    python --version
    Write-Host '  Versao pip:' -ForegroundColor White -NoNewline
    pip --version
    Write-Host ''
    Write-Host '  Pacotes instalados:' -ForegroundColor White
    pip list --format=columns | Select-Object -First 20
    Write-Host '  ... [use pip list para ver todos]' -ForegroundColor DarkGray
    Write-Host ''
}

function global:py-upgrade {
    Write-Host 'Atualizando pip...' -ForegroundColor Cyan
    Enable-Venv | Out-Null
    python -m pip install --upgrade pip
    Write-Host 'Atualizando pacotes comuns...' -ForegroundColor Cyan
    pip install --upgrade setuptools wheel
    Write-Host 'Pacotes atualizados!' -ForegroundColor Green
}

function global:doc-search {
    $term = Read-Host 'Termo para buscar na documentacao'
    if (-not $term) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    Write-Host ('Buscando: ' + $term) -ForegroundColor Cyan
    python -c "import pydoc; pydoc.help('$term')"
}

# ============================================================
#  UTILITARIOS
# ============================================================

function global:py-calc {
    $expr = Read-Host 'Expressao Python'
    if (-not $expr) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    try {
        $result = python -c "print($expr)"
        Write-Host ('Resultado: ' + $result) -ForegroundColor Green
    } catch {
        Write-Host 'Expressao invalida' -ForegroundColor Red
    }
}

function global:py-json {
    $input = Read-Host 'JSON (ou caminho do arquivo)'
    if (-not $input) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    if (Test-Path $input) {
        Write-Host 'Formatando arquivo...' -ForegroundColor Cyan
        python -c "import json; print(json.dumps(json.load(open('$input')), indent=2, ensure_ascii=False))"
    } else {
        Write-Host 'Formatando JSON...' -ForegroundColor Cyan
        python -c "import json; print(json.dumps(json.loads('$input'), indent=2, ensure_ascii=False))"
    }
}

function global:py-encode {
    Write-Host ''
    Write-Host '  Opcoes de codificacao:' -ForegroundColor Cyan
    Write-Host '  [1] Base64 encode' -ForegroundColor White
    Write-Host '  [2] Base64 decode' -ForegroundColor White
    Write-Host '  [3] URL encode' -ForegroundColor White
    Write-Host '  [4] URL decode' -ForegroundColor White
    Write-Host ''
    $choice = Read-Host '  Escolha'
    $text = Read-Host '  Texto'
    
    switch ($choice) {
        '1' { python -c "import base64; print(base64.b64encode('$text'.encode()).decode())" }
        '2' { python -c "import base64; print(base64.b64decode('$text').decode())" }
        '3' { python -c "from urllib.parse import quote; print(quote('$text'))" }
        '4' { python -c "from urllib.parse import unquote; print(unquote('$text'))" }
        default { Write-Host 'Opcao invalida' -ForegroundColor Red }
    }
}

function global:py-hash {
    $input = Read-Host 'Texto ou caminho do arquivo'
    if (-not $input) {
        Write-Host 'Cancelado' -ForegroundColor Yellow
        return
    }
    Write-Host ''
    Write-Host '  Hashes:' -ForegroundColor Cyan
    if (Test-Path $input) {
        python -c "import hashlib; data = open('$input', 'rb').read(); print('MD5:    ', hashlib.md5(data).hexdigest()); print('SHA256: ', hashlib.sha256(data).hexdigest())"
    } else {
        python -c "import hashlib; data = '$input'.encode(); print('MD5:    ', hashlib.md5(data).hexdigest()); print('SHA256: ', hashlib.sha256(data).hexdigest())"
    }
    Write-Host ''
}

# ============================================================
#  ALIAS PRINCIPAL
# ============================================================

Set-Alias -Name devhelp -Value Show-DevHelp -Scope Global -Force
