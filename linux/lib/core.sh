#!/usr/bin/env bash

# Este arquivo e carregado por devshortcuts.sh. Nao use set -e/set -u aqui:
# uma biblioteca carregada no perfil nao deve modificar as opcoes do shell.

if [[ -t 1 && -z ${NO_COLOR:-} ]]; then
    _DS_CYAN=$'\033[36m'
    _DS_GREEN=$'\033[32m'
    _DS_YELLOW=$'\033[33m'
    _DS_RED=$'\033[31m'
    _DS_DIM=$'\033[2m'
    _DS_RESET=$'\033[0m'
else
    _DS_CYAN='' _DS_GREEN='' _DS_YELLOW='' _DS_RED='' _DS_DIM='' _DS_RESET=''
fi

_ds_has() { command -v "$1" >/dev/null 2>&1; }

_ds_error() {
    printf '%sErro:%s %s\n' "$_DS_RED" "$_DS_RESET" "$*" >&2
    return 1
}

_ds_confirm() {
    local prompt=${1:-Continuar?}
    local answer
    [[ ${DEVSHORTCUTS_ASSUME_YES:-0} == 1 ]] && return 0
    read -r -p "$prompt [s/N] " answer
    [[ $answer == [sS] || $answer == [sS][iI][mM] ]]
}

_ds_run() {
    printf '%sExecutando:%s' "$_DS_CYAN" "$_DS_RESET"
    printf ' %q' "$@"
    printf '\n'
    command "$@"
}

_ds_python() {
    if _ds_has python3; then printf '%s\n' python3
    elif _ds_has python; then printf '%s\n' python
    else return 1
    fi
}

_ds_project_type() {
    if [[ -f package.json ]]; then printf '%s\n' node
    elif [[ -f manage.py ]]; then printf '%s\n' django
    elif [[ -f pyproject.toml || -f requirements.txt || -f Pipfile || -f main.py || -f app.py || -f src/main.py ]]; then printf '%s\n' python
    elif [[ -f index.html ]]; then printf '%s\n' html
    else printf '%s\n' unknown
    fi
}

_ds_node_manager() {
    local manager=npm
    if [[ -f pnpm-lock.yaml ]]; then
        manager=pnpm
    elif [[ -f yarn.lock ]]; then
        manager=yarn
    elif [[ -f package-lock.json ]]; then
        manager=npm
    elif [[ -f package.json ]] && _ds_has python3; then
        manager=$(python3 -c 'import json; p=json.load(open("package.json", encoding="utf-8-sig")); print(str(p.get("packageManager", "npm")).split("@")[0])' 2>/dev/null) || manager=npm
        [[ $manager =~ ^(npm|pnpm|yarn)$ ]] || manager=npm
    fi
    _ds_has "$manager" || _ds_error "o projeto requer '$manager', mas ele nao esta no PATH." || return
    printf '%s\n' "$manager"
}

_ds_node_has_script() {
    local script=$1
    local python
    python=$(_ds_python) || return 1
    "$python" - "$script" <<'PY' >/dev/null 2>&1
import json, sys
with open("package.json", encoding="utf-8-sig") as stream:
    package = json.load(stream)
raise SystemExit(0 if sys.argv[1] in package.get("scripts", {}) else 1)
PY
}

_ds_node_script() {
    local script=$1
    shift
    local manager
    _ds_node_has_script "$script" || _ds_error "o script '$script' nao existe em package.json." || return
    manager=$(_ds_node_manager) || return
    _ds_run "$manager" run "$script" "$@"
}

_ds_python_runner() {
    _DS_PYTHON_RUNNER=()
    if [[ -f uv.lock ]]; then
        _ds_has uv || _ds_error "o projeto requer 'uv', mas ele nao esta no PATH." || return
        _DS_PYTHON_RUNNER=(uv run python)
    elif [[ -f poetry.lock ]]; then
        _ds_has poetry || _ds_error "o projeto requer 'poetry', mas ele nao esta no PATH." || return
        _DS_PYTHON_RUNNER=(poetry run python)
    elif [[ -f Pipfile.lock || -f Pipfile ]]; then
        _ds_has pipenv || _ds_error "o projeto requer 'pipenv', mas ele nao esta no PATH." || return
        _DS_PYTHON_RUNNER=(pipenv run python)
    elif [[ -n ${VIRTUAL_ENV:-} && -x ${VIRTUAL_ENV}/bin/python ]]; then
        _DS_PYTHON_RUNNER=("${VIRTUAL_ENV}/bin/python")
    elif [[ -x .venv/bin/python ]]; then
        _DS_PYTHON_RUNNER=(.venv/bin/python)
    elif [[ -x venv/bin/python ]]; then
        _DS_PYTHON_RUNNER=(venv/bin/python)
    else
        local python
        python=$(_ds_python) || _ds_error 'Python nao encontrado no PATH.' || return
        _DS_PYTHON_RUNNER=("$python")
    fi
}

_ds_python_run() {
    _ds_python_runner || return
    _ds_run "${_DS_PYTHON_RUNNER[@]}" "$@"
}

dev-run() {
    case $(_ds_project_type) in
        node)
            if _ds_node_has_script dev; then _ds_node_script dev "$@"
            elif _ds_node_has_script start; then _ds_node_script start "$@"
            else _ds_error "nenhum script 'dev' ou 'start' existe em package.json."
            fi
            ;;
        django) _ds_python_run manage.py runserver "$@" ;;
        python)
            if [[ -f main.py ]]; then _ds_python_run main.py "$@"
            elif [[ -f app.py ]]; then _ds_python_run app.py "$@"
            elif [[ -f src/main.py ]]; then _ds_python_run src/main.py "$@"
            else _ds_error 'nenhum ponto de entrada Python reconhecido.'
            fi
            ;;
        html) _ds_python_run -m http.server "${1:-8000}" ;;
        *) _ds_error 'tipo de projeto nao reconhecido.' ;;
    esac
}

dev-test() {
    if [[ $(_ds_project_type) == node ]]; then _ds_node_script test "$@"
    else _ds_python_run -m pytest "$@"
    fi
}

dev-lint() {
    if [[ $(_ds_project_type) == node ]]; then _ds_node_script lint "$@"
    else _ds_python_run -m ruff check . "$@"
    fi
}

dev-format() {
    if [[ $(_ds_project_type) == node ]]; then _ds_node_script format "$@"
    else _ds_python_run -m ruff format . "$@"
    fi
}

serve() {
    local port=8000
    if [[ ${1:-} =~ ^[0-9]+$ ]]; then port=$1; shift; fi
    if [[ $(_ds_project_type) == django ]]; then
        _ds_python_run manage.py runserver "0.0.0.0:${port}" "$@"
    elif [[ $(_ds_project_type) == html ]]; then
        _ds_python_run -m http.server "$port"
    else
        dev-run "$@"
    fi
}

deps() {
    if [[ -f package.json ]]; then
        local manager
        manager=$(_ds_node_manager) || return
        _ds_run "$manager" install
    elif [[ -f uv.lock || -f pyproject.toml ]] && _ds_has uv; then
        _ds_run uv sync
    elif [[ -f poetry.lock ]] && _ds_has poetry; then
        _ds_run poetry install
    elif [[ -f Pipfile ]] && _ds_has pipenv; then
        _ds_run pipenv sync
    elif [[ -f requirements.txt ]]; then
        _ds_python_run -m pip install -r requirements.txt
    elif [[ -f pyproject.toml ]]; then
        _ds_python_run -m pip install -e .
    else
        _ds_error 'nenhum manifesto de dependencias reconhecido.'
    fi
}

pyvenv() {
    local target=${1:-.venv}
    [[ ! -e $target ]] || _ds_error "$target ja existe." || return
    local python
    python=$(_ds_python) || _ds_error 'Python nao encontrado.' || return
    if _ds_has uv; then
        _ds_run uv venv "$target" || { _ds_error 'nao foi possivel criar o ambiente virtual com uv.'; return; }
    else
        _ds_run "$python" -m venv "$target" || {
            _ds_error 'nao foi possivel criar o ambiente; em Debian/Ubuntu, instale python3-venv.'
            return
        }
    fi
    # shellcheck source=/dev/null
    source "$target/bin/activate"
    printf '%sAmbiente ativo:%s %s\n' "$_DS_GREEN" "$_DS_RESET" "$VIRTUAL_ENV"
}

port() {
    local kill=0 port_number=''
    while (($#)); do
        case $1 in
            --kill|-k) kill=1 ;;
            *) port_number=$1 ;;
        esac
        shift
    done
    [[ $port_number =~ ^[0-9]+$ ]] && ((port_number >= 1 && port_number <= 65535)) || _ds_error 'informe uma porta entre 1 e 65535.' || return
    if _ds_has lsof; then
        lsof -nP -iTCP:"$port_number" -sTCP:LISTEN
        if ((kill)); then
            local pids
            pids=$(lsof -t -iTCP:"$port_number" -sTCP:LISTEN | sort -u)
            [[ -n $pids ]] || _ds_error "nenhum processo escutando na porta $port_number." || return
            _ds_confirm "Encerrar PID(s) ${pids//$'\n'/, }?" || return 1
            # shellcheck disable=SC2086
            kill $pids
        fi
    elif _ds_has ss; then
        ss -ltnp "sport = :$port_number"
        ((kill)) && _ds_error 'a opcao --kill requer lsof.'
    else
        _ds_error 'instale lsof ou iproute2 (ss) para inspecionar portas.'
    fi
}

_ds_doctor_add() {
    _DS_DOCTOR_NAMES+=("$1")
    _DS_DOCTOR_STATUS+=("$2")
    _DS_DOCTOR_DETAILS+=("$3")
}

dev-doctor() {
    local strict=0
    [[ ${1:-} == --strict ]] && strict=1
    _DS_DOCTOR_NAMES=() _DS_DOCTOR_STATUS=() _DS_DOCTOR_DETAILS=()
    local bash_status=OK
    ((BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 3))) || bash_status=FAIL
    _ds_doctor_add Bash "$bash_status" "$BASH_VERSION"

    local tool detail
    for tool in git docker python3 node uv; do
        if _ds_has "$tool"; then
            detail=$($tool --version 2>&1 | head -n 1)
            _ds_doctor_add "$tool" OK "$detail"
        else
            _ds_doctor_add "$tool" WARN 'nao encontrado no PATH'
        fi
    done
    if _ds_has docker; then
        if docker info >/dev/null 2>&1; then _ds_doctor_add 'Docker daemon' OK 'disponivel'
        else _ds_doctor_add 'Docker daemon' WARN 'indisponivel ou sem permissao'
        fi
    fi
    if _ds_has git && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        detail=$(git branch --show-current 2>/dev/null); [[ -n $detail ]] || detail='HEAD destacado'
        _ds_doctor_add 'Repositorio Git' OK "$detail"
    else
        _ds_doctor_add 'Repositorio Git' WARN 'diretorio atual fora de um repositorio'
    fi
    if [[ -n ${VIRTUAL_ENV:-} && -d $VIRTUAL_ENV ]]; then _ds_doctor_add Virtualenv OK "$VIRTUAL_ENV"
    elif [[ -d .venv || -d venv ]]; then _ds_doctor_add Virtualenv WARN 'encontrado, mas inativo'
    else _ds_doctor_add Virtualenv WARN 'nao detectado'
    fi

    local -A seen_path=()
    local -a path_entries=()
    local path_entry missing=0 duplicates=0 count=0
    IFS=: read -r -a path_entries <<<"$PATH"
    for path_entry in "${path_entries[@]}"; do
        ((count++))
        [[ -d $path_entry ]] || ((missing++))
        if [[ -n ${seen_path[$path_entry]+x} ]]; then ((duplicates++)); fi
        seen_path[$path_entry]=1
    done
    local path_status=OK
    ((missing || duplicates)) && path_status=WARN
    _ds_doctor_add PATH "$path_status" "$count entradas; $missing inexistentes; $duplicates duplicadas"

    local write_probe
    if write_probe=$(mktemp ./.devshortcuts-write.XXXXXX 2>/dev/null); then
        rm -f -- "$write_probe"
        _ds_doctor_add Escrita OK "$(pwd)"
    else
        _ds_doctor_add Escrita FAIL "sem permissao em $(pwd)"
    fi

    printf '\n%sDiagnostico do ambiente Linux%s\n' "$_DS_CYAN" "$_DS_RESET"
    printf '%-18s %-6s %s\n' Item Estado Detalhe
    local index failures=0 warnings=0
    for index in "${!_DS_DOCTOR_NAMES[@]}"; do
        printf '%-18s %-6s %s\n' "${_DS_DOCTOR_NAMES[$index]}" "${_DS_DOCTOR_STATUS[$index]}" "${_DS_DOCTOR_DETAILS[$index]}"
        [[ ${_DS_DOCTOR_STATUS[$index]} == FAIL ]] && ((failures++))
        [[ ${_DS_DOCTOR_STATUS[$index]} == WARN ]] && ((warnings++))
    done
    printf 'Resultado: %d falhas, %d avisos\n\n' "$failures" "$warnings"
    ((failures == 0 && (strict == 0 || warnings == 0)))
}

_ds_env_load() {
    local file=$1
    local -n keys_ref=$2 placeholders_ref=$3 duplicates_ref=$4
    local line key value
    local -A observed=()
    while IFS= read -r line || [[ -n $line ]]; do
        [[ $line =~ ^[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=(.*)$ ]] || continue
        key=${BASH_REMATCH[2]}
        value=${BASH_REMATCH[3]}
        value=${value#"${value%%[![:space:]]*}"}; value=${value%"${value##*[![:space:]]}"}
        if [[ $value =~ ^\"(.*)\"$ || $value =~ ^\'(.*)\'$ ]]; then value=${BASH_REMATCH[1]}; fi
        if [[ -n ${observed[$key]+x} ]]; then duplicates_ref+=("$key"); else keys_ref+=("$key"); fi
        observed[$key]=1
        if [[ -z $value || $value =~ ^([Cc][Hh][Aa][Nn][Gg][Ee][-_\ ]?[Mm][Ee]|[Rr][Ee][Pp][Ll][Aa][Cc][Ee][-_\ ]?[Mm][Ee]|TODO|TBD|xxx+|example|sample|senha[_-]?secreta|your[-_].*|sua[-_].*)$ ]]; then
            placeholders_ref+=("$key")
        fi
    done <"$file"
}

_ds_join() { local IFS=', '; printf '%s' "$*"; }

env-check() {
    local file=.env example=.env.example strict=0
    while (($#)); do
        case $1 in
            --file) file=${2:?valor ausente para --file}; shift ;;
            --example) example=${2:?valor ausente para --example}; shift ;;
            --strict) strict=1 ;;
            *) _ds_error "opcao desconhecida: $1"; return ;;
        esac
        shift
    done
    local -a env_keys=() env_placeholders=() env_duplicates=()
    local -a example_keys=() example_placeholders=() example_duplicates=()
    local -a missing=() extra=() tracked_risks=()
    local issues=0 warnings=0 key
    if [[ ! -f $file ]]; then printf '%sProblema:%s arquivo ausente: %s\n' "$_DS_RED" "$_DS_RESET" "$file"; ((issues++))
    else _ds_env_load "$file" env_keys env_placeholders env_duplicates
    fi
    if [[ ! -f $example ]]; then printf '%sProblema:%s referencia ausente: %s\n' "$_DS_RED" "$_DS_RESET" "$example"; ((issues++))
    else _ds_env_load "$example" example_keys example_placeholders example_duplicates
    fi
    : "${example_placeholders[*]}"
    if [[ -f $file && -f $example ]]; then
        for key in "${example_keys[@]}"; do [[ " ${env_keys[*]} " == *" $key "* ]] || missing+=("$key"); done
        for key in "${env_keys[@]}"; do [[ " ${example_keys[*]} " == *" $key "* ]] || extra+=("$key"); done
    fi
    ((${#missing[@]})) && ((issues++))
    if ((${#extra[@]})); then ((strict ? issues++ : warnings++)); fi
    if ((${#env_placeholders[@]})); then ((strict ? issues++ : warnings++)); fi
    if ((${#env_duplicates[@]})); then ((strict ? issues++ : warnings++)); fi
    if ((${#example_duplicates[@]})); then ((strict ? issues++ : warnings++)); fi

    if _ds_has git && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        while IFS= read -r key; do
            local base=${key##*/}
            case ${base,,} in
                .env.example|.env.sample|.env.template) ;;
                .env|.env.*|*.pem|*.key|*.pfx|*.p12|*credential*|*secret*) tracked_risks+=("$key") ;;
            esac
        done < <(git ls-files 2>/dev/null)
        if git ls-files --error-unmatch -- "$file" >/dev/null 2>&1 && [[ " ${tracked_risks[*]} " != *" $file "* ]]; then tracked_risks+=("$file"); fi
        ((${#tracked_risks[@]})) && ((issues++))
        if ! git check-ignore --quiet --no-index -- "$file" 2>/dev/null; then ((warnings++)); fi
    fi

    printf '\n%sVerificacao do ambiente%s\n' "$_DS_CYAN" "$_DS_RESET"
    printf 'Arquivo: %s\nReferencia: %s\n' "$file" "$example"
    printf 'Ausentes: %s\n' "$(if ((${#missing[@]})); then _ds_join "${missing[@]}"; else printf nenhuma; fi)"
    printf 'Extras: %s\n' "$(if ((${#extra[@]})); then _ds_join "${extra[@]}"; else printf nenhuma; fi)"
    printf 'Placeholders: %s\n' "$(if ((${#env_placeholders[@]})); then _ds_join "${env_placeholders[@]}"; else printf nenhum; fi)"
    printf 'Riscos Git: %s\n' "$(if ((${#tracked_risks[@]})); then _ds_join "${tracked_risks[@]}"; else printf nenhum; fi)"
    printf 'Resultado: %d problemas, %d avisos\n\n' "$issues" "$warnings"
    ((issues == 0))
}

env-new() {
    local target=${1:-.env}
    [[ ! -e $target ]] || _ds_confirm "$target ja existe. Sobrescrever?" || return 1
    local python secret jwt
    python=$(_ds_python) || _ds_error 'Python necessario para gerar chaves seguras.' || return
    secret=$($python -c 'import secrets; print(secrets.token_hex(32))') || return
    jwt=$($python -c 'import secrets; print(secrets.token_hex(16))') || return
    local previous_umask
    previous_umask=$(umask)
    umask 077
    printf '%s\n' 'APP_NAME=meu-app' 'APP_ENV=development' 'APP_DEBUG=true' 'APP_PORT=8000' 'DB_HOST=localhost' 'DB_PORT=5432' 'DB_NAME=meu_banco' 'DB_USER=usuario' 'DB_PASSWORD=change-me' "SECRET_KEY=$secret" "JWT_SECRET=$jwt" 'API_KEY=change-me' 'REDIS_URL=redis://localhost:6379' >"$target"
    umask "$previous_umask"
    printf '%s criado com permissao 600.\n' "$target"
}

env-show() {
    local file=${1:-.env}
    [[ -f $file ]] || _ds_error "$file nao encontrado." || return
    local line key value
    while IFS= read -r line || [[ -n $line ]]; do
        if [[ $line =~ ^([^=]+)=(.*)$ ]]; then
            key=${BASH_REMATCH[1]}; value=${BASH_REMATCH[2]}
            if [[ ${key^^} =~ (PASSWORD|PASS|PWD|SECRET|KEY|TOKEN|AUTH|CREDENTIAL|PRIVATE|DATABASE_URL|DB_URL|DSN|CONNECTION_STRING|COOKIE) ]]; then
                printf '%s=********\n' "$key"
            else printf '%s=%s\n' "$key" "$value"
            fi
        else printf '%s\n' "$line"
        fi
    done <"$file"
}

env-copy() {
    local source=${1:-.env.example} target=${2:-.env}
    [[ -f $source ]] || _ds_error "$source nao encontrado." || return
    [[ ! -e $target ]] || _ds_confirm "$target ja existe. Sobrescrever?" || return 1
    cp -- "$source" "$target" && chmod 600 "$target"
}

env-edit() {
    local file=${1:-.env}
    [[ -e $file ]] || _ds_error "$file nao encontrado." || return
    "${EDITOR:-nano}" "$file"
}

myip() {
    printf 'IP local: %s\n' "$(hostname -I 2>/dev/null | awk '{print $1}')"
    if _ds_has curl; then printf 'IP publico: %s\n' "$(curl -fsS --max-time 5 https://api.ipify.org 2>/dev/null || printf indisponivel)"
    fi
}

flush-dns() {
    if _ds_has resolvectl; then sudo resolvectl flush-caches
    elif _ds_has systemd-resolve; then sudo systemd-resolve --flush-caches
    elif _ds_has nscd; then sudo systemctl restart nscd
    else _ds_error 'nenhum resolvedor com limpeza de cache foi detectado.'
    fi
}

sysinfo() {
    printf 'Sistema: %s\nKernel: %s\nCPU: %s\n' "$(. /etc/os-release 2>/dev/null; printf '%s' "${PRETTY_NAME:-Linux}")" "$(uname -r)" "$(nproc) nucleos"
    free -h 2>/dev/null || true
    df -h / 2>/dev/null || true
}

recycle() {
    local force=0
    [[ ${1:-} == --force ]] && force=1
    local trash=${XDG_DATA_HOME:-$HOME/.local/share}/Trash/files
    [[ -d $trash ]] || { printf 'Lixeira vazia.\n'; return 0; }
    ((force)) || _ds_confirm 'Esvaziar a lixeira do usuario?' || return 1
    find "$trash" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
}

path-edit() {
    local index=1 entry
    local old_ifs=$IFS; IFS=:
    for entry in $PATH; do printf '%2d  %s\n' "$index" "$entry"; ((index++)); done
    IFS=$old_ifs
    "${EDITOR:-nano}" "${HOME}/.bashrc"
}

devhelp() {
    local topic=${1:-all}
    case $topic in
        all)
            printf '\n%sDevShortcuts Linux v%s%s - 67 atalhos para Bash\n\n' "$_DS_CYAN" "$DEVSHORTCUTS_LINUX_VERSION" "$_DS_RESET"
            printf '%-10s %-8s %s\n' Grupo Atalhos Descricao
            printf '%-10s %-8s %s\n' git 11 'Git e branches' docker 10 'Containers e Compose' env 5 'Ambiente e segredos' dev 10 'Execucao e qualidade' sys 5 'Sistema Linux' web 5 'Django, Flask e FastAPI' data 4 'Dados e notebooks' auto 3 'Scripts e lint' ml 2 'Machine Learning' ops 4 'Deploy e GitHub' study 4 'Estudos e Python' tools 4 'JSON, hash, encode e calculadora'
            printf '\nUse: devhelp <grupo>\n\n'
            ;;
        git) printf '%s\n' 'gs ga gcom gpush gpull glog gb gco gdiff gnew ginit' ;;
        docker) printf '%s\n' 'dps dpsa dimg dup ddown drestart dlogs dexec dclean dinit' ;;
        env) printf '%s\n' 'env-new env-edit env-show env-copy env-check' ;;
        dev) printf '%s\n' 'serve deps mkproj pyvenv port dev-doctor dev-run dev-test dev-lint dev-format' ;;
        sys) printf '%s\n' 'myip flush-dns sysinfo recycle path-edit' ;;
        web) printf '%s\n' 'dj-start dj-app flask-new fastapi-new api-test' ;;
        data) printf '%s\n' 'jup nb-new csv-view data-check' ;;
        auto) printf '%s\n' 'script-new py-run py-lint' ;;
        ml) printf '%s\n' 'ml-env ml-notebook' ;;
        ops) printf '%s\n' 'req-gen req-freeze deploy-check gh-init' ;;
        study) printf '%s\n' 'study-new py-version py-upgrade doc-search' ;;
        tools) printf '%s\n' 'py-calc py-json py-encode py-hash' ;;
        *)
            if declare -F "$topic" >/dev/null; then type "$topic"
            else _ds_error "ajuda nao encontrada: $topic"
            fi
            ;;
    esac
}
