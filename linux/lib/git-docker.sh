#!/usr/bin/env bash

_ds_require() { _ds_has "$1" || _ds_error "comando necessario nao encontrado: $1"; }
_ds_git_repo() { git rev-parse --is-inside-work-tree >/dev/null 2>&1; }

gs() { _ds_require git && git status "$@"; }
ga() { _ds_require git || return; if (($#)); then git add -- "$@"; else git add -- .; fi; }
glog() { local count=${1:-20}; _ds_require git && git log --oneline --graph --decorate -n "$count"; }
gb() { _ds_require git || return; if (($#)); then git branch --list "*$1*"; else git branch; fi; }
gdiff() { _ds_require git && git diff "$@"; }

gcom() {
    _ds_require git && _ds_git_repo || return 1
    local message=${*:-}
    if [[ -z $message ]]; then
        git diff --cached --stat
        read -r -p 'Mensagem do commit: ' message
    fi
    [[ -n $message ]] || _ds_error 'mensagem vazia; commit cancelado.' || return
    git commit -m "$message"
}

gpush() {
    _ds_require git && _ds_git_repo || return 1
    local remote=${1:-} branch=${2:-}
    if [[ -z $branch ]]; then branch=$(git branch --show-current); fi
    [[ -n $branch ]] || _ds_error 'HEAD destacado; informe a branch.' || return
    if [[ -z $remote ]]; then
        remote=$(git config --get "branch.${branch}.remote" 2>/dev/null)
        [[ -n $remote && $remote != . ]] || remote=origin
    fi
    git remote get-url "$remote" >/dev/null 2>&1 || _ds_error "remote inexistente: $remote" || return
    if git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' >/dev/null 2>&1; then
        git push "$remote" "$branch"
    else
        git push -u "$remote" "$branch"
    fi
}

gpull() {
    _ds_require git && _ds_git_repo || return 1
    local remote=${1:-} branch=${2:-}
    if [[ -z $branch ]]; then branch=$(git branch --show-current); fi
    [[ -n $branch ]] || _ds_error 'HEAD destacado; informe a branch.' || return
    if [[ -z $remote ]]; then
        remote=$(git config --get "branch.${branch}.remote" 2>/dev/null)
        [[ -n $remote && $remote != . ]] || remote=origin
    fi
    git remote get-url "$remote" >/dev/null 2>&1 || _ds_error "remote inexistente: $remote" || return
    git pull "$remote" "$branch"
}

gco() {
    _ds_require git && _ds_git_repo || return 1
    local branch=${1:-}
    if [[ -z $branch ]]; then
        local -a branches=()
        mapfile -t branches < <(git for-each-ref --format='%(refname:short)' refs/heads | sort)
        ((${#branches[@]})) || _ds_error 'nenhuma branch local.' || return
        local index
        for index in "${!branches[@]}"; do printf '[%d] %s\n' "$((index + 1))" "${branches[$index]}"; done
        read -r -p 'Numero da branch: ' index
        [[ $index =~ ^[0-9]+$ ]] && ((index >= 1 && index <= ${#branches[@]})) || _ds_error 'opcao invalida.' || return
        branch=${branches[$((index - 1))]}
    fi
    git checkout "$branch"
}

gnew() {
    _ds_require git && _ds_git_repo || return 1
    local name=${1:-} base=${2:-}
    [[ -n $name ]] || read -r -p 'Nome da nova branch: ' name
    [[ $name =~ ^[A-Za-z0-9._/-]+$ ]] || _ds_error 'nome de branch invalido.' || return
    if [[ -n $base ]]; then git checkout -b "$name" "$base"; else git checkout -b "$name"; fi
}

ginit() {
    _ds_require git || return
    local default_branch=${2:-main}
    if _ds_git_repo; then _ds_confirm 'Ja existe um repositorio. Continuar?' || return 1; fi
    git init -b "$default_branch" 2>/dev/null || { git init && git branch -M "$default_branch"; } || return
    if [[ ! -e .gitignore ]]; then
        printf '%s\n' '.env' '.env.*' '!.env.example' '*.pem' '*.key' '.venv/' 'venv/' '__pycache__/' '*.py[cod]' '.pytest_cache/' '.ruff_cache/' 'node_modules/' 'dist/' 'build/' '.idea/' '.vscode/' '*.log' >.gitignore
        printf '.gitignore seguro criado.\n'
    fi
}

dps() { _ds_require docker && docker ps "$@"; }
dpsa() { _ds_require docker && docker ps -a "$@"; }
dimg() { _ds_require docker && docker images "$@"; }
dup() { _ds_require docker && docker compose up -d "$@"; }
ddown() { _ds_require docker && docker compose down "$@"; }
drestart() { _ds_require docker && docker compose restart "$@"; }
dlogs() { _ds_require docker && docker compose logs -f "$@"; }

dexec() {
    _ds_require docker || return
    local container=${1:-} shell_command=${2:-/bin/sh}
    if [[ -z $container ]]; then
        local -a containers=()
        mapfile -t containers < <(docker ps --format '{{.Names}}')
        ((${#containers[@]})) || _ds_error 'nenhum container ativo.' || return
        local index
        for index in "${!containers[@]}"; do printf '[%d] %s\n' "$((index + 1))" "${containers[$index]}"; done
        read -r -p 'Numero do container: ' index
        [[ $index =~ ^[0-9]+$ ]] && ((index >= 1 && index <= ${#containers[@]})) || _ds_error 'opcao invalida.' || return
        container=${containers[$((index - 1))]}
    fi
    docker exec -it "$container" "$shell_command"
}

dclean() {
    local force=0 dry_run=0 argument
    for argument in "$@"; do
        case $argument in --force) force=1 ;; --dry-run) dry_run=1 ;; *) _ds_error "opcao desconhecida: $argument"; return ;; esac
    done
    if ((dry_run)); then
        printf '%s\n' 'docker container prune -f' 'docker image prune -f' 'docker volume prune -f'
        return 0
    fi
    _ds_require docker || return
    ((force)) || _ds_confirm 'Limpar containers parados, imagens sem uso e volumes orfaos?' || return 1
    docker container prune -f && docker image prune -f && docker volume prune -f
}

dinit() {
    local force=0
    [[ ${1:-} == --force ]] && force=1
    if [[ -e Dockerfile || -e compose.yaml || -e docker-compose.yml ]]; then
        ((force)) || _ds_confirm 'Arquivos Docker ja existem. Sobrescrever?' || return 1
    fi
    local project_type port=8000
    project_type=$(_ds_project_type)
    if [[ -f .env ]]; then
        local detected_port
        detected_port=$(awk -F= '$1 == "APP_PORT" {gsub(/[[:space:]]/, "", $2); print $2; exit}' .env)
        [[ $detected_port =~ ^[0-9]+$ ]] && port=$detected_port
    fi
    case $project_type in
        node)
            local node_script=start node_manager=npm
            _ds_node_has_script start || node_script=dev
            [[ -f pnpm-lock.yaml ]] && node_manager=pnpm
            [[ -f yarn.lock ]] && node_manager=yarn
            cat >Dockerfile <<EOF
FROM node:22-alpine
WORKDIR /app
COPY . .
RUN if [ -f pnpm-lock.yaml ]; then corepack enable && pnpm install --frozen-lockfile; elif [ -f yarn.lock ]; then corepack enable && yarn install --frozen-lockfile; elif [ -f package-lock.json ]; then npm ci; else npm install; fi
EXPOSE ${port}
CMD ["${node_manager}", "run", "${node_script}"]
EOF
            ;;
        django|python)
            local docker_command='CMD ["python", "main.py"]'
            if [[ $project_type == django ]]; then docker_command="CMD [\"python\", \"manage.py\", \"runserver\", \"0.0.0.0:${port}\"]"; fi
            cat >Dockerfile <<EOF
FROM python:3.13-slim
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
COPY . .
RUN pip install --no-cache-dir uv && if [ -f uv.lock ]; then uv sync --frozen; elif [ -f requirements.txt ]; then pip install --no-cache-dir -r requirements.txt; elif [ -f pyproject.toml ]; then uv sync; fi
EXPOSE ${port}
${docker_command}
EOF
            ;;
        *) _ds_error 'dinit suporta projetos Node.js e Python.'; return ;;
    esac
    local env_block=''
    if [[ -f .env ]]; then env_block=$'    env_file:\n      - .env\n'; fi
    cat >compose.yaml <<EOF
services:
  app:
    build: .
${env_block}    ports:
      - "${port}:${port}"
EOF
    printf '%s\n' '.git' '.env' '.env.*' '!.env.example' '.venv' 'venv' 'node_modules' '__pycache__' '*.log' >.dockerignore
    printf 'Dockerfile, compose.yaml e .dockerignore criados.\n'
}
