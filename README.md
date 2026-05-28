# DevShortcuts v2.0

**61 atalhos PowerShell** para acelerar tarefas cotidianas de desenvolvimento no Windows.

Coleção abrangente de comandos para Git, Docker, Python, Django, Flask, FastAPI, Data Science, Machine Learning e muito mais.

## 🚀 Instalação

Execute o instalador:

```powershell
.\install.ps1
```

Depois reinicie o PowerShell ou execute:

```powershell
. $PROFILE
```

## 📖 Sistema de Ajuda

### Ajuda Geral
```powershell
devhelp              # Lista todos os grupos
devhelp <grupo>      # Lista atalhos de um grupo específico
devhelp <comando>    # Ajuda detalhada de um comando
```

### Grupos Disponíveis
- `git` - Controle de versão
- `docker` - Containers e orquestração
- `env` - Variáveis de ambiente
- `dev` - Desenvolvimento geral
- `sys` - Sistema e utilitários
- `web` - Desenvolvimento web (Django, Flask, FastAPI)
- `data` - Data Science e análise
- `auto` - Automação e scripts
- `ml` - Machine Learning
- `ops` - DevOps e deploy
- `study` - Estudo e organização
- `tools` - Ferramentas utilitárias

### Sub-ajuda Detalhada
Comandos complexos possuem ajuda específica com exemplos:

```powershell
devhelp mkproj       # Estrutura de projeto completa
devhelp fastapi-new  # Projeto FastAPI com exemplos
devhelp py-encode    # Codificação/decodificação
devhelp ml-env       # Ambiente de Machine Learning
```

## 🎯 Grupos de Atalhos

### Git (11 atalhos)
Comandos Git simplificados com prompts interativos e semi-automação.

- `gs` - git status (verifica se está em repo Git)
- `ga` - git add . (confirma adição de arquivos)
- `gcom` - git commit com prompt inteligente:
  - Mostra arquivos no staging
  - Sugere convenções de commit (feat, fix, docs, etc)
  - Valida se há arquivos staged
- `gpush` - git push com detecção automática:
  - Detecta remote configurado
  - Detecta branch atual
  - Configura upstream se necessário
  - Pergunta se quer adicionar remote se não existir
- `gpull` - git pull com detecção automática:
  - Detecta remote configurado
  - Detecta branch atual
  - Configura upstream se necessário
- `glog` - git log (últimos 20 commits em grafo)
- `gb` - git branch (lista branches)
- `gco` - git checkout com prompt melhorado:
  - Lista branches numeradas
  - Marca branch atual com *
  - Valida se já está na branch selecionada
- `gdiff` - git diff
- `gnew` - Cria nova branch com escolha de base:
  - [1] Branch atual
  - [2] main
  - [3] Outra branch (especificar)
- `ginit` - Inicializa repositório Git semi-automático:
  - Pergunta nome do repositório (padrão: nome da pasta)
  - Pergunta branch padrão (padrão: main)
  - Opcional: adicionar remote origin
  - Opcional: criar primeiro commit
  - Opcional: fazer push inicial

> **Nota:** Os comandos `gc`, `gp` e `gl` foram renomeados para `gcom`, `gpush` e `gpull` respectivamente para evitar conflitos com aliases nativos do PowerShell (Get-Content, Get-ItemProperty, Get-Location).

#### Exemplo de uso do ginit:
```powershell
ginit
# Nome do repositorio [padrao: minha-app]: minha-api
# Branch padrao [main]: main
# Adicionar remote origin? [s/N]: s
# URL do repositorio remoto: https://github.com/user/minha-api.git
# Criar primeiro commit? [s/N]: s
# Mensagem do commit [Initial commit]: feat: inicializa projeto
# Fazer push para origin? [s/N]: s
```

### Docker (10 atalhos)
Gerenciamento de containers e Docker Compose com geração inteligente de arquivos.

- `dps` - docker ps (containers ativos)
- `dpsa` - docker ps -a (todos os containers)
- `dimg` - docker images
- `dup` - docker compose up -d (inicia em background)
- `ddown` - docker compose down (para containers)
- `drestart` - docker compose restart
- `dlogs` - docker compose logs -f (logs em tempo real)
- `dexec` - docker exec -it (prompt com lista de containers)
- `dclean` - Remove containers e imagens paradas
- `dinit` - Gera arquivos Docker personalizados com detecção inteligente:
  - **Leitura automática do .env:**
    - APP_NAME (nome do container)
    - APP_PORT (porta da aplicação)
    - DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD (PostgreSQL)
    - REDIS_URL (cache Redis)
  - **Detecção de tipo de projeto:**
    - Django (detecta manage.py)
    - Python (detecta requirements.txt)
    - Node.js (detecta package.json)
    - Java (detecta pom.xml)
    - Go (detecta go.mod)
  - **Detecção de virtualenv:**
    - Detecta venv ou .venv automaticamente
    - Extrai versão do Python instalada
    - Usa na imagem base (ex: python:3.11-slim)
  - **Geração personalizada:**
    - Dockerfile otimizado para o tipo de projeto
    - docker-compose.yml com serviços detectados
    - .dockerignore com exclusões apropriadas
  - **Configuração de serviços:**
    - PostgreSQL (se DB_* no .env)
    - Redis (se REDIS_URL no .env)
    - Volumes persistentes para banco
    - Dependências entre serviços

#### Exemplo de uso do dinit:
```powershell
# 1. Crie seu .env primeiro
env-new
# Edite com suas configurações

# 2. Execute dinit
dinit
# Detecta: Django, Python 3.11 do venv
# Lê do .env: APP_NAME=minha-api, APP_PORT=8000
# Detecta: PostgreSQL e Redis configurados
# Gera: Dockerfile + docker-compose.yml + .dockerignore

# 3. Inicie os containers
dup
# Inicia: app + db + redis em containers
```

#### Arquivos gerados pelo dinit (exemplo Django):

**Dockerfile:**
```dockerfile
FROM python:3.11-slim
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
RUN apt-get update && apt-get install -y gcc
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 8000
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
```

**docker-compose.yml:**
```yaml
version: '3.8'
services:
  app:
    build: .
    container_name: minha-api
    ports: ["8000:8000"]
    env_file: .env
    depends_on: [db, redis]
  db:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: api_db
      POSTGRES_USER: admin
      POSTGRES_PASSWORD: secret123
  redis:
    image: redis:7-alpine
```

### .env (4 atalhos)
Gerenciamento de variáveis de ambiente.

- `env-new` - Cria .env com template padrão (APP, DB, Auth, etc)
- `env-edit` - Abre .env no editor padrão
- `env-show` - Exibe .env mascarando secrets (PASSWORD, SECRET, KEY, TOKEN)
- `env-copy` - Copia .env.example para .env

### Dev (5 atalhos)
Desenvolvimento geral e gerenciamento de projetos.

- `serve` - Inicia servidor local com detecção automática:
  - Django: `python manage.py runserver`
  - FastAPI: `uvicorn main:app --reload`
  - Flask: `flask run`
  - Node.js: `npm run dev` ou `npm start`
  - HTML: `python -m http.server 8000`

- `deps` - Instala dependências com ativação automática de venv:
  - Python: `pip install -r requirements.txt`
  - Node.js: `npm install`
  - pipenv: `pipenv install`
  - poetry: `poetry install`
  - **Detecta e ativa `venv` ou `.venv` automaticamente**

- `mkproj` - Cria estrutura completa de projeto:
  - Pastas: `src/`, `tests/`, `docs/`
  - Arquivos: `README.md`, `.gitignore`, `.env.example`
  - Opcional: `Dockerfile` e `docker-compose.yml`
  - Pode criar na pasta atual ou em nova pasta

- `pyvenv` - Cria e ativa virtualenv Python
- `port` - Mostra processos em uma porta específica

### Sistema (5 atalhos)
Utilitários do sistema Windows.

- `myip` - Mostra IP local e público
- `flush-dns` - Limpa cache DNS do Windows
- `sysinfo` - Informações do sistema (OS, CPU, RAM, discos)
- `recycle` - Limpa lixeira
- `path-edit` - Abre editor de PATH do Windows

### Web Dev (5 atalhos)
Desenvolvimento web com frameworks Python.

- `dj-start` - Cria projeto Django completo:
  - Executa `django-admin startproject`
  - Cria pastas: `apps/`, `static/`, `templates/`, `media/`
  - Estrutura organizada e pronta para uso

- `dj-app` - Cria app Django com estrutura:
  - Executa `python manage.py startapp`
  - Cria pastas: `templates/`, `urls/`
  - Deve ser executado dentro de um projeto Django

- `flask-new` - Cria projeto Flask básico:
  - `app.py` com rotas `/` e `/health`
  - `requirements.txt` com Flask e python-dotenv
  - Pastas: `templates/`, `static/`

- `fastapi-new` - Cria projeto FastAPI moderno:
  - `main.py` com CORS configurado
  - Estrutura: `app/routers/`, `app/models/`, `app/schemas/`
  - `requirements.txt` com FastAPI, Uvicorn, Pydantic
  - Rotas: `/` e `/health`
  - Documentação automática: `/docs` (Swagger) e `/redoc`

- `api-test` - Testa APIs HTTP:
  - Prompt para URL e método (GET/POST/PUT/DELETE)
  - Exibe status code e resposta

### Data Science (4 atalhos)
Ferramentas para análise de dados.

- `jup` - Inicia Jupyter Notebook:
  - **Ativa venv/.venv automaticamente**
  - Instala Jupyter se não estiver presente
  - Executa `jupyter notebook`

- `nb-new` - Cria notebook Jupyter com template:
  - Imports: pandas, numpy, matplotlib, seaborn
  - Configurações de display e estilo
  - Células de exemplo para carregamento de dados

- `csv-view` - Visualiza CSV no terminal:
  - Exibe as primeiras 10 linhas
  - Usa pandas para formatação

- `data-check` - Análise rápida de dataset:
  - Shape (linhas e colunas)
  - Tipos de dados (dtypes)
  - Valores nulos por coluna
  - Estatísticas descritivas (describe)

### Automação (3 atalhos)
Criação e execução de scripts Python.

- `script-new` - Cria script Python profissional:
  - Shebang e encoding UTF-8
  - Docstring com metadados
  - argparse com `--input` e `--output`
  - Tratamento de erros (KeyboardInterrupt, Exception)
  - Entry point `if __name__ == "__main__"`

- `py-run` - Executa script Python:
  - Prompt para nome do arquivo
  - Tratamento de erros melhorado

- `py-lint` - Executa linting de código:
  - **Ativa venv/.venv automaticamente**
  - flake8: verifica estilo PEP 8 (max-line-length=120)
  - black: verifica formatação (modo check)
  - isort: verifica ordem de imports
  - Instala automaticamente se não estiverem presentes
  - Exclui venv/.venv das verificações

### Machine Learning (2 atalhos)
Ambiente e notebooks para ML.

- `ml-env` - Cria ambiente de Machine Learning:
  - **Usa venv/.venv existente ou cria novo**
  - Instala: numpy, pandas, scikit-learn
  - Instala: matplotlib, seaborn
  - Instala: tensorflow, keras, torch, torchvision
  - Instala: jupyter
  - Aviso: instalação pode levar vários minutos (~2GB)

- `ml-notebook` - Cria notebook de ML com template:
  - Imports: numpy, pandas, sklearn, matplotlib, seaborn
  - Células prontas para:
    - Carregamento de dados
    - Preprocessamento (train_test_split, StandardScaler)
    - Treinamento (RandomForestClassifier)
    - Avaliação (classification_report, confusion_matrix)

### DevOps (4 atalhos)
Ferramentas para deploy e versionamento.

- `req-gen` - Gera requirements.txt:
  - Executa `pip freeze > requirements.txt`

- `req-freeze` - Congela dependências:
  - Alias para `req-gen`
  - Útil para garantir versões exatas

- `deploy-check` - Verifica preparação para deploy:
  - Verifica existência de `.env`
  - Verifica existência de `requirements.txt`
  - Verifica existência de `.gitignore`
  - Verifica migrations pendentes (Django)
  - Lista problemas encontrados

- `gh-init` - Inicializa repositório Git:
  - Executa `git init`
  - Adiciona todos os arquivos
  - Cria commit inicial
  - Prompt para adicionar remote (opcional)

### Estudo (4 atalhos)
Organização e aprendizado.

- `study-new` - Cria pasta de estudo organizada:
  - Pastas: `notebooks/`, `data/`, `scripts/`
  - `README.md` com template:
    - Descrição do projeto
    - Objetivos (checklist)
    - Recursos (links para documentação)
    - Seção de notas

- `py-version` - Mostra informações do Python:
  - Versão do Python
  - Versão do pip
  - Lista os 20 primeiros pacotes instalados

- `py-upgrade` - Atualiza pip e pacotes:
  - **Ativa venv/.venv automaticamente**
  - Atualiza pip para última versão
  - Atualiza setuptools e wheel

- `doc-search` - Busca na documentação Python:
  - Prompt para termo de busca
  - Usa pydoc para exibir documentação

### Utilitários (4 atalhos)
Ferramentas rápidas do dia a dia.

- `py-calc` - Calculadora rápida:
  - Avalia expressões Python
  - Exemplo: `2**10 + 5*3` → `1039`

- `py-json` - Formata JSON:
  - Aceita JSON direto ou caminho de arquivo
  - Formata com indentação de 2 espaços
  - Suporta caracteres Unicode (ensure_ascii=False)

- `py-encode` - Codificação/decodificação:
  - [1] Base64 encode: "Hello" → "SGVsbG8="
  - [2] Base64 decode: "SGVsbG8=" → "Hello"
  - [3] URL encode: "hello world" → "hello%20world"
  - [4] URL decode: "hello%20world" → "hello world"

- `py-hash` - Gera hashes criptográficos:
  - Aceita texto direto ou caminho de arquivo
  - Gera MD5 (128 bits)
  - Gera SHA256 (256 bits)
  - Aviso: MD5 não é seguro para senhas

## 🔧 Funcionalidades Especiais

### Detecção Automática de Ambiente Virtual
Métodos que instalam dependências detectam e ativam automaticamente `venv` ou `.venv`:

```powershell
# Se existir venv ou .venv na pasta atual:
deps
# Saída:
#   Instalando dependencias Python...
#   Ativando venv...
#   (instala pacotes no ambiente virtual)
```

**Métodos com detecção automática:**
- `deps` - Instala dependências
- `jup` - Inicia Jupyter
- `py-lint` - Executa linting
- `ml-env` - Cria ambiente de ML
- `py-upgrade` - Atualiza pacotes

### Templates Inteligentes
- `.env.example` com variáveis comuns (APP, DB, Auth, Redis)
- `.gitignore` abrangente (Python, Node, Docker, IDEs, etc)
- Dockerfile otimizado para Python 3.11
- docker-compose.yml com PostgreSQL e Redis

### Prompts Interativos
- `gcom` - Prompt para mensagem de commit
- `gco` - Lista branches numeradas para seleção
- `dexec` - Lista containers numerados para seleção
- `mkproj` - Pergunta nome e se quer Docker
- `env-new` - Confirma sobrescrita se .env já existe

## 📝 Exemplos de Uso

### Criar projeto FastAPI completo
```powershell
fastapi-new          # Cria estrutura do projeto
cd meu-projeto
deps                 # Instala dependências (ativa venv se existir)
serve                # Inicia servidor (detecta FastAPI)
# Acesse: http://localhost:8000/docs
```

### Workflow de Data Science
```powershell
study-new analise-vendas
cd analise-vendas
nb-new exploracao    # Cria notebook com imports
jup                  # Inicia Jupyter (ativa venv)
# No notebook:
# df = pd.read_csv('data/vendas.csv')
# data-check '../data/vendas.csv'  # Em outro terminal
```

### Deploy de projeto Django
```powershell
dj-start meu-site
cd meu-site
dj-app blog
# ... desenvolvimento ...
deploy-check         # Verifica se está pronto
req-gen              # Gera requirements.txt
gh-init              # Inicializa Git
```

### Limpeza e manutenção
```powershell
dclean               # Limpa Docker
recycle              # Limpa lixeira
flush-dns            # Limpa cache DNS
sysinfo              # Verifica recursos do sistema
```

## 🔄 Atualização

Para atualizar após modificar o script:

```powershell
.\install.ps1
```

O instalador detecta automaticamente se já está instalado e atualiza.

## 🗑️ Desinstalação

Execute o desinstalador:

```powershell
.\uninstall.ps1
```

Depois reinicie o PowerShell.

## 📊 Estatísticas

- **59 atalhos** organizados em 12 grupos
- **18 comandos** com sub-ajuda detalhada
- **5 métodos** com detecção automática de venv
- **Detecção inteligente** de frameworks (Django, Flask, FastAPI, Node.js)
- **Templates completos** para projetos Python, Docker e ML

## 🎓 Ideal para

- Estudantes de Python
- Desenvolvedores web (Django, Flask, FastAPI)
- Cientistas de dados
- Engenheiros de Machine Learning
- DevOps e SREs
- Qualquer desenvolvedor que usa PowerShell no Windows

## 📄 Licença

Este projeto é de código aberto e está disponível para uso livre.

---

**Dica:** Use `devhelp` frequentemente para descobrir novos atalhos e melhorar sua produtividade!
