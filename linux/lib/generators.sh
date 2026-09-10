#!/usr/bin/env bash

_ds_valid_name() { [[ $1 =~ ^[A-Za-z][A-Za-z0-9_-]*$ ]]; }

mkproj() {
    local name=${1:-} with_docker=0
    shift 2>/dev/null || true
    [[ ${1:-} == --docker ]] && with_docker=1
    [[ -n $name ]] || read -r -p 'Nome do projeto: ' name
    _ds_valid_name "$name" || _ds_error 'nome de projeto invalido.' || return
    [[ ! -e $name ]] || _ds_error "$name ja existe." || return
    mkdir -p "$name"/{src,tests,docs}
    printf '# %s\n' "$name" >"$name/README.md"
    printf '%s\n' 'APP_ENV=development' 'APP_DEBUG=true' >"$name/.env.example"
    printf '%s\n' '.env' '.env.*' '!.env.example' '.venv/' 'venv/' '__pycache__/' '.pytest_cache/' '.ruff_cache/' 'node_modules/' 'dist/' 'build/' >"$name/.gitignore"
    printf '' >"$name/src/__init__.py"
    printf '' >"$name/tests/__init__.py"
    if ((with_docker)); then (cd "$name" && dinit); fi
    printf 'Projeto criado: %s\n' "$name"
}

dj-start() {
    local name=${1:-}
    [[ -n $name ]] || read -r -p 'Nome do projeto Django: ' name
    _ds_valid_name "$name" || _ds_error 'nome de projeto invalido.' || return
    _ds_has django-admin || _ds_error 'django-admin nao encontrado; ative o ambiente com Django.' || return
    [[ ! -e $name ]] || _ds_error "$name ja existe." || return
    mkdir "$name" && django-admin startproject config "$name" || return
    mkdir -p "$name"/{apps,static,templates,media}
    printf '%s\n' '.env' '.venv/' '__pycache__/' '*.py[cod]' 'db.sqlite3' 'media/' >"$name/.gitignore"
    printf 'Projeto Django criado: %s\n' "$name"
}

dj-app() {
    local name=${1:-}
    [[ -f manage.py ]] || _ds_error 'manage.py nao encontrado.' || return
    [[ -n $name ]] || read -r -p 'Nome do app: ' name
    _ds_valid_name "$name" || _ds_error 'nome de app invalido.' || return
    [[ ! -e $name ]] || _ds_error "$name ja existe." || return
    _ds_python_run manage.py startapp "$name" || return
    mkdir -p "$name/templates/$name" "$name/static/$name"
    cat >"$name/urls.py" <<'PY'
from django.urls import path

urlpatterns = []
PY
    printf 'App Django criado: %s\n' "$name"
}

flask-new() {
    local name=${1:-}
    [[ -n $name ]] || read -r -p 'Nome do projeto Flask: ' name
    _ds_valid_name "$name" || _ds_error 'nome de projeto invalido.' || return
    [[ ! -e $name ]] || _ds_error "$name ja existe." || return
    mkdir -p "$name"/{templates,static,tests}
    cat >"$name/app.py" <<'PY'
from flask import Flask, jsonify, render_template

app = Flask(__name__)


@app.get("/")
def home():
    return render_template("index.html")


@app.get("/health")
def health():
    return jsonify(status="ok")


if __name__ == "__main__":
    app.run(debug=True)
PY
    printf '%s\n' '<!doctype html>' '<html lang="pt-BR"><title>Flask</title><h1>Aplicacao pronta</h1></html>' >"$name/templates/index.html"
    printf 'Flask>=3.0,<4.0\n' >"$name/requirements.txt"
    printf 'Projeto Flask criado: %s\n' "$name"
}

fastapi-new() {
    local name=${1:-} force=0
    [[ ${2:-} == --force || ${1:-} == --force ]] && force=1
    [[ $name == --force ]] && name=''
    [[ -n $name ]] || read -r -p 'Nome do projeto FastAPI: ' name
    _ds_valid_name "$name" || _ds_error 'nome de projeto invalido.' || return
    if [[ -e $name ]]; then ((force)) || _ds_error "$name ja existe; use --force." || return; fi
    mkdir -p "$name/tests"
    cat >"$name/main.py" <<'PY'
import json
import os

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="API")
origins = json.loads(os.getenv("CORS_ORIGINS", "[]"))
if origins:
    app.add_middleware(CORSMiddleware, allow_origins=origins, allow_methods=["*"], allow_headers=["*"])


@app.get("/")
def root() -> dict[str, str]:
    return {"message": "API pronta"}


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}
PY
    printf '%s\n' 'fastapi>=0.115,<1.0' 'uvicorn[standard]>=0.30,<1.0' >"$name/requirements.txt"
    printf 'CORS_ORIGINS=[]\n' >"$name/.env.example"
    printf 'Projeto FastAPI criado: %s\n' "$name"
}

api-test() {
    _ds_require curl || return
    local url=${1:-http://localhost:8000/health} method=${2:-GET} body=${3:-}
    local -a arguments=(-fsS -X "${method^^}" -H 'Accept: application/json')
    [[ -z $body ]] || arguments+=(-H 'Content-Type: application/json' --data "$body")
    curl "${arguments[@]}" "$url"
    printf '\n'
}

jup() {
    if _ds_has jupyter-lab; then jupyter-lab "$@"
    elif _ds_has jupyter; then jupyter notebook "$@"
    else _ds_python_run -m jupyterlab "$@"
    fi
}

nb-new() {
    local name=${1:-notebook}
    [[ $name == *.ipynb ]] || name+=.ipynb
    [[ ! -e $name ]] || _ds_error "$name ja existe." || return
    local python
    python=$(_ds_python) || _ds_error 'Python nao encontrado.' || return
    "$python" - "$name" <<'PY'
import json, sys
notebook = {
    "cells": [
        {"cell_type": "markdown", "metadata": {}, "source": ["# Analise\n"]},
        {"cell_type": "code", "execution_count": None, "metadata": {}, "outputs": [], "source": ["import pandas as pd\n", "import numpy as np\n"]},
    ],
    "metadata": {"kernelspec": {"display_name": "Python 3", "language": "python", "name": "python3"}},
    "nbformat": 4,
    "nbformat_minor": 5,
}
with open(sys.argv[1], "w", encoding="utf-8") as stream:
    json.dump(notebook, stream, indent=2, ensure_ascii=False)
PY
    printf 'Notebook criado: %s\n' "$name"
}

csv-view() {
    local file=${1:-} lines=${2:-10}
    [[ -f $file ]] || _ds_error 'arquivo CSV nao encontrado.' || return
    local python
    python=$(_ds_python) || _ds_error 'Python nao encontrado.' || return
    "$python" - "$file" "$lines" <<'PY'
import csv, itertools, sys
with open(sys.argv[1], encoding="utf-8-sig", newline="") as stream:
    rows = list(itertools.islice(csv.reader(stream), int(sys.argv[2]) + 1))
if not rows:
    raise SystemExit("CSV vazio")
widths = [max(len(row[i]) if i < len(row) else 0 for row in rows) for i in range(max(map(len, rows)))]
for row in rows:
    print(" | ".join((row[i] if i < len(row) else "").ljust(widths[i]) for i in range(len(widths))))
PY
}

data-check() {
    local file=${1:-}
    [[ -f $file ]] || _ds_error 'arquivo de dados nao encontrado.' || return
    _ds_python_run - "$file" <<'PY'
import csv, sys
from collections import Counter
with open(sys.argv[1], encoding="utf-8-sig", newline="") as stream:
    reader = csv.DictReader(stream)
    rows = list(reader)
print(f"Linhas: {len(rows)}")
print(f"Colunas: {len(reader.fieldnames or [])}")
for column in reader.fieldnames or []:
    empty = sum(not row.get(column, "").strip() for row in rows)
    print(f"- {column}: {empty} vazios; {len(Counter(row.get(column, '') for row in rows))} valores distintos")
PY
}

script-new() {
    local name=${1:-script}
    [[ $name == *.py ]] || name+=.py
    [[ ! -e $name ]] || _ds_error "$name ja existe." || return
    cat >"$name" <<'PY'
#!/usr/bin/env python3
"""Script de linha de comando."""

import argparse


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input")
    args = parser.parse_args()
    print(args.input or "Pronto")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
PY
    chmod 755 "$name"
    printf 'Script criado: %s\n' "$name"
}

py-run() {
    local file=${1:-}
    [[ -f $file ]] || _ds_error 'script Python nao encontrado.' || return
    shift
    _ds_python_run "$file" "$@"
}

py-lint() {
    local path=${1:-.}
    _ds_python_run -m ruff check "$path"
}

ml-env() {
    local preset=${1:-core} target=${2:-.venv}
    pyvenv "$target" || return
    local -a packages=(numpy pandas scikit-learn matplotlib seaborn jupyterlab)
    case $preset in
        core|1) ;;
        pytorch|2) packages+=(torch torchvision) ;;
        tensorflow|3) packages+=(tensorflow) ;;
        full|4) packages+=(torch torchvision tensorflow xgboost) ;;
        *) _ds_error 'preset valido: core, pytorch, tensorflow ou full.'; return ;;
    esac
    _ds_run python -m pip install "${packages[@]}"
}

ml-notebook() {
    local name=${1:-modelo}
    [[ $name == *.ipynb ]] || name+=.ipynb
    [[ ! -e $name ]] || _ds_error "$name ja existe." || return
    local python
    python=$(_ds_python) || return
    "$python" - "$name" <<'PY'
import json, sys
cells = [
    ("markdown", ["# Pipeline de Machine Learning\n"]),
    ("code", ["import pandas as pd\n", "from sklearn.model_selection import train_test_split\n", "from sklearn.ensemble import RandomForestClassifier\n", "from sklearn.metrics import classification_report\n"]),
    ("markdown", ["## Carregamento e validacao dos dados\n"]),
    ("code", ["# df = pd.read_csv('dados.csv')\n", "# display(df.head())\n"]),
]
notebook_cells = []
for kind, source in cells:
    cell = {"cell_type": kind, "metadata": {}, "source": source}
    if kind == "code": cell.update(execution_count=None, outputs=[])
    notebook_cells.append(cell)
notebook = {"cells": notebook_cells, "metadata": {"kernelspec": {"display_name": "Python 3", "language": "python", "name": "python3"}}, "nbformat": 4, "nbformat_minor": 5}
with open(sys.argv[1], "w", encoding="utf-8") as stream: json.dump(notebook, stream, indent=2, ensure_ascii=False)
PY
    printf 'Notebook ML criado: %s\n' "$name"
}

req-gen() {
    _ds_python_runner || return
    "${_DS_PYTHON_RUNNER[@]}" -m pip freeze >requirements.txt && printf 'requirements.txt atualizado.\n'
}
req-freeze() { req-gen; }

deploy-check() {
    local issues=0
    printf 'Auditoria pre-deploy\n'
    if [[ -f .env ]]; then
        if _ds_has git && git check-ignore --quiet --no-index .env 2>/dev/null; then printf '[OK] .env ignorado\n'
        else printf '[FALHA] .env nao ignorado\n'; ((issues++))
        fi
        if grep -Eq '^[[:space:]]*(APP_)?DEBUG[[:space:]]*=[[:space:]]*(true|1|yes|on)' .env; then printf '[FALHA] DEBUG ativo\n'; ((issues++)); fi
    else printf '[AVISO] .env ausente\n'
    fi
    if _ds_has git && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        if [[ -n $(git status --porcelain) ]]; then printf '[FALHA] alteracoes nao commitadas\n'; ((issues++)); else printf '[OK] Git limpo\n'; fi
    fi
    if [[ -f manage.py ]]; then _ds_python_run manage.py makemigrations --check --dry-run || ((issues++)); fi
    printf 'Resultado: %d falhas\n' "$issues"
    ((issues == 0))
}

gh-init() {
    local url=${1:-}
    _ds_git_repo || ginit || return
    if [[ -n $url ]]; then
        if git remote get-url origin >/dev/null 2>&1; then git remote set-url origin "$url"
        else git remote add origin "$url"
        fi
    elif _ds_has gh; then gh repo create --source=. --remote=origin
    else _ds_error 'informe a URL ou instale GitHub CLI (gh).'
    fi
}

study-new() {
    local name=${1:-estudos}
    _ds_valid_name "$name" || _ds_error 'nome invalido.' || return
    [[ ! -e $name ]] || _ds_error "$name ja existe." || return
    mkdir -p "$name"/{notebooks,data,scripts,notes}
    printf '# %s\n\n- [ ] Definir objetivo\n- [ ] Registrar referencias\n- [ ] Criar exercicios\n' "$name" >"$name/README.md"
}

py-version() {
    local python
    python=$(_ds_python) || _ds_error 'Python nao encontrado.' || return
    "$python" --version
    "$python" -m pip --version 2>/dev/null || true
    printf 'Virtualenv: %s\n' "${VIRTUAL_ENV:-inativo}"
}

py-upgrade() { _ds_python_run -m pip install --upgrade pip setuptools wheel; }

doc-search() {
    local term=${1:-}
    [[ -n $term ]] || read -r -p 'Termo para pydoc: ' term
    _ds_python_run -m pydoc "$term"
}

py-calc() {
    local expression=${*:-}
    [[ -n $expression ]] || read -r -p 'Expressao: ' expression
    local python
    python=$(_ds_python) || return
    "$python" - "$expression" <<'PY'
import ast, math, operator, sys
ops = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv, ast.FloorDiv: operator.floordiv, ast.Mod: operator.mod, ast.Pow: operator.pow}
unary = {ast.UAdd: operator.pos, ast.USub: operator.neg}
names = {"pi": math.pi, "e": math.e}
funcs = {"abs": abs, "round": round, "sqrt": math.sqrt, "sin": math.sin, "cos": math.cos, "tan": math.tan, "log": math.log}
def evaluate(node):
    if isinstance(node, ast.Expression): return evaluate(node.body)
    if isinstance(node, ast.Constant) and type(node.value) in (int, float): return node.value
    if isinstance(node, ast.BinOp) and type(node.op) in ops: return ops[type(node.op)](evaluate(node.left), evaluate(node.right))
    if isinstance(node, ast.UnaryOp) and type(node.op) in unary: return unary[type(node.op)](evaluate(node.operand))
    if isinstance(node, ast.Name) and node.id in names: return names[node.id]
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id in funcs and not node.keywords: return funcs[node.func.id](*(evaluate(arg) for arg in node.args))
    raise ValueError("expressao nao permitida")
try: print(evaluate(ast.parse(sys.argv[1].replace("^", "**"), mode="eval")))
except Exception as exc: raise SystemExit(f"Erro: {exc}")
PY
}

py-json() {
    local input=${1:-}
    [[ -n $input ]] || read -r -p 'JSON ou arquivo: ' input
    local python
    python=$(_ds_python) || return
    "$python" - "$input" <<'PY'
import json, pathlib, sys
source = pathlib.Path(sys.argv[1])
value = source.read_text(encoding="utf-8-sig") if source.is_file() else sys.argv[1]
print(json.dumps(json.loads(value), indent=2, ensure_ascii=False, sort_keys=True))
PY
}

py-encode() {
    local value=${1:-} mode=${2:-b64enc}
    [[ -n $value ]] || read -r -p 'Texto: ' value
    local python
    python=$(_ds_python) || return
    "$python" - "$value" "$mode" <<'PY'
import base64, sys, urllib.parse
value, mode = sys.argv[1:]
actions = {
    "b64enc": lambda: base64.b64encode(value.encode()).decode(),
    "b64dec": lambda: base64.b64decode(value, validate=True).decode(),
    "urlenc": lambda: urllib.parse.quote(value, safe=""),
    "urldec": lambda: urllib.parse.unquote(value),
}
if mode not in actions: raise SystemExit("modo valido: b64enc, b64dec, urlenc, urldec")
print(actions[mode]())
PY
}

py-hash() {
    local input=${1:-} algorithm=${2:-all}
    [[ -n $input ]] || read -r -p 'Texto ou arquivo: ' input
    local python
    python=$(_ds_python) || return
    "$python" - "$input" "${algorithm,,}" <<'PY'
import hashlib, pathlib, sys
value, requested = sys.argv[1:]
path = pathlib.Path(value)
data = path.read_bytes() if path.is_file() else value.encode()
algorithms = ["md5", "sha256"] if requested == "all" else [requested]
allowed = {"md5", "sha1", "sha256", "sha512"}
for algorithm in algorithms:
    if algorithm not in allowed: raise SystemExit("algoritmo invalido")
    print(f"{algorithm.upper():7} {hashlib.new(algorithm, data).hexdigest()}")
PY
}
