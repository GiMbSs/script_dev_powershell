# DevShortcuts

**67 atalhos de terminal de alta produtividade**, disponíveis para PowerShell no Windows e Bash no Linux.

Coleção abrangente de comandos para Git, Docker, Python, Django, Flask, FastAPI, Data Science, Machine Learning e utilitários do sistema.

| Plataforma | Versão | Implementação |
| --- | --- | --- |
| Windows | 2.3.0 | Módulo PowerShell 5.1/7 |
| Linux | 1.0.0 | Biblioteca Bash 4.3+ |

---

## 🚀 Instalação no Windows

Execute o instalador no PowerShell (compatível com Windows PowerShell 5.1 e PowerShell 7+):

```powershell
.\install.ps1
```

Depois reinicie o PowerShell ou execute:

```powershell
. $PROFILE
```

O instalador mantém no perfil apenas um bloco delimitado, cria um backup antes de alterá-lo e pode ser inspecionado sem aplicar mudanças:

```powershell
.\install.ps1 -WhatIf
```

### Instalação no Linux

```bash
./linux/install.sh
source ~/.bashrc
```

O instalador Linux usa apenas o escopo do usuário, mantém um bloco delimitado no `.bashrc`, cria backup e também aceita simulação:

```bash
./linux/install.sh --dry-run
```

Consulte [linux/README.md](linux/README.md) para dependências, diferenças de parâmetros e desinstalação.

---

## 📖 Sistema de Ajuda

### Ajuda Geral
```powershell
devhelp              # Lista todos os grupos e atalhos
devhelp <grupo>      # Lista atalhos de um grupo específico (ex: devhelp web)
devhelp <comando>    # Ajuda detalhada de um comando (ex: devhelp port)
```

### Grupos Disponíveis
- `git` - Controle de versão inteligente
- `docker` - Containers, compose e geração de templates
- `env` - Variáveis de ambiente e mascaramento seguro de secrets
- `dev` - Desenvolvimento, dependências, servidores e inspeção de portas
- `sys` - Sistema e utilitários (IP, DNS, CPU, RAM, PATH)
- `web` - Desenvolvimento web (Django, Flask, FastAPI, testes HTTP)
- `data` - Data Science e análise (Jupyter, CSV nativo/pandas)
- `auto` - Automação, scripts CLI e linting moderno (Ruff, Flake8)
- `ml` - Machine Learning sob medida e notebooks
- `ops` - Auditoria pré-deploy, requirements e Git init
- `study` - Estudo, organização e inspeção Python
- `tools` - Utilitários nativos e rápidos (JSON, Hash, Encode, Calc)

---

## 🎯 Grupos de Atalhos

As funções abaixo existem nas duas edições. Os exemplos detalhados usam a sintaxe PowerShell; no Linux, opções nomeadas seguem a convenção GNU, como `--force`, `--kill` e `--strict`.

### Git (11 atalhos)
Comandos Git simplificados com suporte a argumentos diretos e prompts inteligentes.

- `gs [args]` - `git status` (com ou sem flags adicionais).
- `ga [arquivos]` - `git add` (padrão: `.` ou arquivos especificados).
- `gcom [msg]` - Commit inteligente. Se a mensagem for passada (`gcom "feat: auth"`), commita diretamente. Se vazio, exibe arquivos no staging e convenções (feat, fix, docs, refactor, etc).
- `gpush [remote] [branch]` - `git push` com detecção automática de upstream; parâmetros explícitos são sempre respeitados.
- `gpull [remote] [branch]` - `git pull` usando o upstream atual ou o destino informado explicitamente.
- `glog [qtd]` - `git log --oneline --graph` (padrão: últimos 20 commits).
- `gb [pattern]` - Lista branches ou filtra por padrão.
- `gco [branch]` - Checkout direto (`gco main`) ou menu interativo numerado (`gco`).
- `gdiff [args]` - `git diff`.
- `gnew [nome] [base]` - Cria nova branch diretamente ou com menu de escolha de base.
- `ginit [nome] [branch]` - Inicializa repositório Git com opção automática de gerar `.gitignore` seguro para evitar commit de `.env` e credenciais.

---

### Docker (10 atalhos)
Gerenciamento de containers e Docker Compose com geração inteligente de arquivos.

- `dps [args]` - `docker ps` (containers ativos)
- `dpsa [args]` - `docker ps -a` (todos os containers)
- `dimg [args]` - `docker images`
- `dup [args]` - `docker compose up -d`
- `ddown [args]` - `docker compose down`
- `drestart [svc]` - `docker compose restart`
- `dlogs [svc]` - `docker compose logs -f`
- `dexec [container] [cmd]` - Executa shell no container (direto ou via menu numerado)
- `dclean [-Force]` - Remove containers, imagens não utilizadas e volumes órfãos; suporta `-WhatIf` e confirmação
- `dinit` - Gera `Dockerfile`, `docker-compose.yml` e `.dockerignore` personalizados:
  - Detecção automática de tipo de projeto (Django, Python, Node.js, etc.)
  - Leitura inteligente do `.env` (Portas, Banco PostgreSQL, Redis)
  - Proteção contra sobrescrita acidental de arquivos existentes

---

### .env (5 atalhos)
Gerenciamento seguro de variáveis de ambiente.

- `env-new [destino]` - Cria `.env` completo com template padrão e chaves seguras geradas automaticamente.
- `env-edit [arquivo]` - Abre o arquivo `.env` no VS Code ou Notepad.
- `env-show [arquivo]` - Exibe o `.env` no terminal mascarando senhas e chaves sensíveis (`PASSWORD`, `SECRET`, `KEY`, `TOKEN`, `AUTH`).
- `env-copy [src] [dst]` - Copia `.env.example` para `.env` com confirmação de sobrescrita.
- `env-check [-File .env] [-ExampleFile .env.example] [-Strict] [-PassThru]` - Compara chaves ausentes/extras, aponta placeholders e duplicatas e detecta possíveis arquivos sensíveis rastreados pelo Git sem revelar valores.

---

### Dev (10 atalhos)
Servidores locais, pacotes e gerenciamento de processos.

- `serve [porta]` - Inicia servidor de desenvolvimento com detecção automática de framework (Django, FastAPI, Flask, Node.js, HTML) na porta desejada (padrão: `8000`).
- `deps` - Instala dependências com suporte a **`uv`** (ultra-rápido), `pip`, `npm`, `pnpm`, `yarn` e `poetry`.
- `mkproj [nome] [-WithDocker]` - Cria estrutura completa de projeto (`src/`, `tests/`, `docs/`, `README.md`, `.gitignore`, `.env.example`, `Dockerfile`, `docker-compose.yml`).
- `pyvenv [nome]` - Cria e ativa um virtualenv Windows válido (`.venv` ou `venv`) na sessão atual via dot-sourcing.
- `port [porta] [-Kill]` - Inspeciona listeners na porta TCP, validando o intervalo `1..65535`:
  - Exibe **Nome do Processo** (`node.exe`, `python.exe`, `postgres.exe`, etc.), PID, Estado e Caminho do executável.
  - Oferece opção interativa ou flag `-Kill` para encerrar o processo travado na porta.
- `dev-doctor [-PassThru]` - Diagnostica PowerShell, Git, Docker, Python, Node.js, uv, repositório Git, virtualenv, PATH e permissão de escrita; pode retornar resultado estruturado para automação.
- `dev-run [args]` - Executa `dev`/`start` em Node.js ou o ponto de entrada reconhecido em Python.
- `dev-test [args]` - Executa o script `test` do Node.js ou `python -m pytest`.
- `dev-lint [args]` - Executa o script `lint` do Node.js ou `python -m ruff check .`.
- `dev-format [args]` - Executa o script `format` do Node.js ou `python -m ruff format .`.

Os comandos unificados respeitam `pnpm-lock.yaml`, `yarn.lock`, `package-lock.json`, `uv.lock`, `poetry.lock` e `Pipfile`. Se o gerenciador exigido não estiver disponível, o comando informa o problema sem instalar pacotes nem trocar de ferramenta silenciosamente.

---

### Sistema (5 atalhos)
Utilitários nativos para o Windows.

- `myip` - Exibe IPv4 local e IP público com verificação de conectividade.
- `flush-dns` - Limpa o cache DNS do Windows (`ipconfig /flushdns`).
- `sysinfo` - Relatório do sistema com uso de CPU, memória RAM (%) e espaço em disco.
- `recycle` - Esvazia a lixeira do Windows de forma segura.
- `path-edit` - Exibe todas as entradas do PATH organizadas e oferece atalho para abrir o editor de variáveis do Windows.

---

### Web Dev (5 atalhos)
Desenvolvimento rápido para a web.

- `dj-start [nome]` - Cria projeto Django estruturado com pastas `apps/`, `static/`, `templates/` e `media/`.
- `dj-app [nome]` - Cria app Django com a estrutura de templates recomendada (`<app>/templates/<app>/`) e módulo `urls/`.
- `flask-new [nome]` - Cria projeto Flask moderno com rotas `/` e `/health`.
- `fastapi-new [nome] [-Force]` - Cria projeto FastAPI com origens CORS explícitas via `CORS_ORIGINS`, estrutura modular e documentação Swagger em `/docs`.
- `api-test [url] [metodo] [body]` - Testa endpoints HTTP e formata automaticamente a resposta JSON no terminal.

---

### Data Science (4 atalhos)
Ferramentas de análise e exploração de dados.

- `jup` - Inicia Jupyter Notebook/Lab ativando o virtualenv automaticamente.
- `nb-new [nome] [-Force]` - Cria notebook `.ipynb` pré-configurado com imports essenciais (`pandas`, `numpy`, `matplotlib`, `seaborn`).
- `csv-view [arquivo] [linhas]` - Visualiza arquivo CSV no terminal de forma rápida e imune a erros de escape de barras no Windows.
- `data-check [arquivo]` - Resumo estatístico do dataset (dimensões, tipos de colunas, valores nulos e describe).

---

### Automação (3 atalhos)
Criação e qualidade de scripts Python.

- `script-new [nome] [-Force]` - Cria script Python profissional com `argparse` (`--input`, `--output`), docstring e tratamento de exceções.
- `py-run [arquivo] [args]` - Executa script Python com tratamento amigável de erros.
- `py-lint [caminho]` - Executa linting e formatação com prioridade para **`ruff`** (100x mais rápido), com suporte adicional a `black`, `flake8`, `isort` e `mypy`.

---

### Machine Learning (2 atalhos)
Ambiente e templates para Machine Learning.

- `ml-env [preset]` - Cria e instala ambiente virtual sob medida:
  - `[1]` Core ML (NumPy, Pandas, Scikit-Learn, Matplotlib, Seaborn, Jupyter)
  - `[2]` Core ML + PyTorch
  - `[3]` Core ML + TensorFlow
  - `[4]` Full (Todos os frameworks)
- `ml-notebook [nome] [-Force]` - Cria notebook com pipeline completo de ML (carga de dados, pré-processamento, treino com RandomForest e métricas de avaliação).

---

### DevOps (4 atalhos)
Versionamento e auditoria pré-deploy.

- `req-gen` - Gera `requirements.txt` a partir do virtualenv ativo.
- `req-freeze` - Congela versões estritas de dependências.
- `deploy-check` - Auditoria pré-deploy completa:
  - Checa se `.env` existe e se **está protegido no `.gitignore`**
  - Checa se há flags de `DEBUG` ativas
  - Checa migrations pendentes do Django
  - Checa arquivos não commitados no Git
- `gh-init [url]` - Inicializa repositório Git com suporte integrado ao GitHub CLI (`gh`).

---

### Estudo (4 atalhos)
Organização do aprendizado.

- `study-new [nome] [-Force]` - Cria estrutura de estudos com pastas `notebooks/`, `data/`, `scripts/` e checklist em `README.md`.
- `py-version` - Exibe versão do Python, Pip, virtualenv ativo e pacotes instalados.
- `py-upgrade` - Atualiza `pip`, `setuptools` e `wheel` no ambiente ativo.
- `doc-search [termo]` - Pesquisa rápida na documentação oficial via `pydoc`.

---

### Utilitários (4 atalhos nativos)
Ferramentas nativas do PowerShell/C# (.NET) instantâneas:

- `py-calc [expressao]` - Avalia expressões por um parser restrito, sem `eval` arbitrário; aceita `^` ou `**` para potência (ex: `py-calc "2^10 + 50"`).
- `py-json [json_ou_arquivo]` - Formata e valida JSON diretamente de string ou arquivo com indentação perfeita.
- `py-encode [texto] [tipo]` - Codifica e decodifica Base64 e URL de forma nativa e sem limites de caracteres.
- `py-hash [texto_ou_arquivo] [ALL|SHA256|MD5|SHA1]` - Gera hashes para arquivos ou strings; o padrão `ALL` exibe MD5 e SHA256.

---

## 💡 Exemplos de Produtividade

### 1. Inspecionar e liberar uma porta ocupada
```powershell
# Ver qual processo está rodando na porta 8000
port 8000

# Matar diretamente o processo que está travando a porta 3000
port 3000 -Kill
```

### 2. Criar e testar uma API FastAPI em segundos
```powershell
fastapi-new minha-api
cd minha-api
deps
serve 8000
# Acesse http://localhost:8000/docs
```

### 3. Commit rápido com convenções
```powershell
# Commit direto
gcom "feat: adiciona integracao com stripe"

# Ou sem argumentos para ver os arquivos staged e escolher o tipo
gcom
```

---

## 🔄 Atualização e Desinstalação

- **Windows:** execute novamente `.\install.ps1`; para remover, use `.\uninstall.ps1`.
- **Linux:** execute novamente `./linux/install.sh`; para remover, use `~/.local/share/devshortcuts/uninstall.sh`.

---

## 🧱 Estrutura e desenvolvimento

O carregador `devshortcuts.ps1` preserva compatibilidade com instalações antigas. A implementação está em `DevShortcuts/DevShortcuts.psm1`, e o manifesto controla explicitamente os comandos públicos. Helpers de detecção, parsing e execução não poluem mais a sessão global.

Para validar localmente:

```powershell
Install-Module Pester -RequiredVersion 6.2.0 -Scope CurrentUser
Install-Module PSScriptAnalyzer -RequiredVersion 1.25.0 -Scope CurrentUser

Test-ModuleManifest .\DevShortcuts\DevShortcuts.psd1
Invoke-ScriptAnalyzer -Path . -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
Invoke-Pester .\tests
```

No Linux:

```bash
bash -n linux/devshortcuts.sh linux/lib/*.sh linux/install.sh linux/uninstall.sh
shellcheck -x linux/devshortcuts.sh linux/lib/*.sh linux/install.sh linux/uninstall.sh linux/tests/run.sh
bash linux/tests/run.sh
```

O workflow de CI executa as verificações em Windows PowerShell 5.1, PowerShell 7 e Ubuntu/Bash.
