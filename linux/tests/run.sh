#!/usr/bin/env bash
set -uo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
# shellcheck source=linux/devshortcuts.sh
source "$repo_root/linux/devshortcuts.sh"

passed=0
failed=0

run_test() {
    local name=$1
    shift
    if ("$@"); then
        printf 'PASS  %s\n' "$name"
        ((passed++)) || true
    else
        printf 'FAIL  %s\n' "$name" >&2
        ((failed++)) || true
    fi
}

with_temp() {
    local callback=$1
    local root
    root=$(mktemp -d)
    (cd "$root" && "$callback")
    local status=$?
    rm -rf -- "$root"
    return "$status"
}

test_public_api() {
    local -a expected=(
        devhelp gs ga gcom gpush gpull glog gb gco gdiff gnew ginit
        dps dpsa dimg dup ddown drestart dlogs dexec dclean dinit
        env-new env-edit env-show env-copy env-check
        serve deps mkproj pyvenv port dev-doctor dev-run dev-test dev-lint dev-format
        myip flush-dns sysinfo recycle path-edit
        dj-start dj-app flask-new fastapi-new api-test
        jup nb-new csv-view data-check script-new py-run py-lint
        ml-env ml-notebook req-gen req-freeze deploy-check gh-init
        study-new py-version py-upgrade doc-search py-calc py-json py-encode py-hash
    )
    local item
    [[ ${#expected[@]} -eq 68 ]] || return
    for item in "${expected[@]}"; do declare -F "$item" >/dev/null || return; done
}

test_help() { devhelp | grep -q '67 atalhos para Bash' && devhelp env | grep -q env-check; }

_test_env_new_body() {
    env-new generated.env >/dev/null || return
    [[ $(stat -c %a generated.env) == 600 ]] || return
    local shown
    shown=$(env-show generated.env) || return
    grep -q '^SECRET_KEY=\*\*\*\*\*\*\*\*$' <<<"$shown" || return
    ! grep -q '^SECRET_KEY=[0-9a-f]' <<<"$shown"
}
test_env_new() { with_temp _test_env_new_body; }

_test_env_check_body() {
    printf '%s\n' 'A=example' 'B=example' >.env.example
    printf '%s\n' 'A=valor-ultrassecreto' 'C=change-me' >.env
    local output status
    output=$(env-check --strict 2>&1); status=$?
    [[ $status -eq 1 ]] || return
    grep -q 'Ausentes: B' <<<"$output" || return
    grep -q 'Extras: C' <<<"$output" || return
    grep -q 'Placeholders: C' <<<"$output" || return
    ! grep -Eq 'valor-ultrassecreto|change-me' <<<"$output"
}
test_env_check() { with_temp _test_env_check_body; }

test_calculator() {
    [[ $(py-calc '2^10 + 50') == 1074 ]] || return
    ! py-calc '__import__("os").getcwd()' >/dev/null 2>&1
}

test_json_encode_hash() {
    grep -q '"a": 1' < <(py-json '{"a":1}') || return
    [[ $(py-encode 'ola mundo' urlenc) == ola%20mundo ]] || return
    [[ $(py-encode b2xh b64dec) == ola ]] || return
    py-hash teste sha256 | grep -q '^SHA256 '
}

_test_generators_body() {
    script-new worker >/dev/null || return
    fastapi-new api >/dev/null || return
    flask-new web >/dev/null || return
    nb-new analysis >/dev/null || return
    ml-notebook model >/dev/null || return
    python3 -m py_compile worker.py api/main.py web/app.py || return
    python3 - <<'PY'
import json
for path in ("analysis.ipynb", "model.ipynb"):
    with open(path, encoding="utf-8") as stream:
        assert json.load(stream)["nbformat"] == 4
PY
}
test_generators() { with_temp _test_generators_body; }

_test_git_init_body() {
    ginit >/dev/null || return
    git rev-parse --is-inside-work-tree >/dev/null || return
    grep -qx '.env' .gitignore && grep -qx '!.env.example' .gitignore
}
test_git_init() { with_temp _test_git_init_body; }

_test_docker_generators_body() {
    mkdir python node
    (cd python && touch manage.py requirements.txt && dinit >/dev/null && grep -q 'manage.py.*runserver' Dockerfile && ! grep -q 'env_file' compose.yaml) || return
    printf '%s\n' '{"scripts":{"dev":"vite"}}' >node/package.json
    touch node/pnpm-lock.yaml
    (cd node && dinit >/dev/null && grep -q '"pnpm", "run", "dev"' Dockerfile)
}
test_docker_generators() { with_temp _test_docker_generators_body; }

_test_node_dispatch_body() {
    mkdir bin
    cat >bin/pnpm <<'SH'
#!/usr/bin/env bash
printf '%s\n' "$*" >"$DS_TEST_LOG"
SH
    chmod +x bin/pnpm
    printf '%s\n' '{"scripts":{"lint":"eslint ."}}' >package.json
    touch pnpm-lock.yaml
    export DS_TEST_LOG=$PWD/call.log
    PATH="$PWD/bin:$PATH" dev-lint >/dev/null || return
    [[ $(<call.log) == 'run lint' ]]
}
test_node_dispatch() { with_temp _test_node_dispatch_body; }

_test_python_dispatch_body() {
    mkdir bin
    cat >bin/uv <<'SH'
#!/usr/bin/env bash
printf '%s\n' "$*" >"$DS_TEST_LOG"
SH
    chmod +x bin/uv
    touch pyproject.toml uv.lock
    export DS_TEST_LOG=$PWD/call.log
    PATH="$PWD/bin:$PATH" dev-test >/dev/null || return
    [[ $(<call.log) == 'run python -m pytest' ]]
}
test_python_dispatch() { with_temp _test_python_dispatch_body; }

_test_missing_script_body() {
    printf '%s\n' '{"scripts":{"test":"vitest"}}' >package.json
    ! dev-format >/dev/null 2>&1
}
test_missing_script() { with_temp _test_missing_script_body; }

test_doctor() {
    local output
    output=$(dev-doctor) || return
    grep -q '^Bash ' <<<"$output" && grep -q '^PATH ' <<<"$output" && grep -q '^Escrita ' <<<"$output"
}

_test_virtualenv_body() {
    python3 -m venv --without-pip .venv || return
    # shellcheck source=/dev/null
    source .venv/bin/activate
    [[ $VIRTUAL_ENV == "$PWD/.venv" ]] || return
    [[ $(py-calc '6 * 7') == 42 ]] || return
    script-new inside >/dev/null && .venv/bin/python -m py_compile inside.py
}
test_virtualenv() { with_temp _test_virtualenv_body; }

test_installation() {
    local root profile install
    root=$(mktemp -d)
    profile=$root/.bashrc
    install=$root/.local/share/devshortcuts
    printf '# linha do usuario\n' >"$profile"
    HOME="$root" bash "$repo_root/linux/install.sh" --install-root "$install" --profile "$profile" >/dev/null || return
    HOME="$root" bash "$repo_root/linux/install.sh" --install-root "$install" --profile "$profile" >/dev/null || return
    [[ $(grep -c '^# >>> DevShortcuts Linux >>>$' "$profile") -eq 1 ]] || return
    HOME="$root" bash --noprofile --norc -c "source '$install/devshortcuts.sh'; declare -F devhelp env-check >/dev/null" || return
    HOME="$root" bash "$install/uninstall.sh" --install-root "$install" --profile "$profile" --force >/dev/null || return
    [[ ! -e $install ]] && grep -q '^# linha do usuario$' "$profile" && ! grep -q 'DevShortcuts Linux' "$profile"
    local status=$?
    rm -rf -- "$root"
    return "$status"
}

test_uninstall_guard() {
    local root
    root=$(mktemp -d)
    mkdir -p "$root/not-ours"
    if HOME="$root" bash "$repo_root/linux/uninstall.sh" --install-root "$root/not-ours" --profile "$root/.bashrc" --force >/dev/null 2>&1; then rm -rf -- "$root"; return 1; fi
    [[ -d $root/not-ours ]]
    local status=$?
    rm -rf -- "$root"
    return "$status"
}

run_test 'API publica completa' test_public_api
run_test 'ajuda e contagem' test_help
run_test 'env-new seguro e env-show mascarado' test_env_new
run_test 'env-check sem vazamento' test_env_check
run_test 'calculadora restrita' test_calculator
run_test 'JSON, encode e hash' test_json_encode_hash
run_test 'geradores Python e notebooks' test_generators
run_test 'inicializacao Git segura' test_git_init
run_test 'templates Docker' test_docker_generators
run_test 'dispatch Node por lockfile' test_node_dispatch
run_test 'dispatch Python por lockfile' test_python_dispatch
run_test 'script Node ausente falha' test_missing_script
run_test 'diagnostico do ambiente' test_doctor
run_test 'execucao em virtualenv real' test_virtualenv
run_test 'instalacao idempotente' test_installation
run_test 'protecao do desinstalador' test_uninstall_guard

printf '\nResultado: %d aprovados, %d falhos\n' "$passed" "$failed"
((failed == 0))
