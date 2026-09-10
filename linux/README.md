# DevShortcuts Linux 1.0

Edição Bash dos 67 atalhos do DevShortcuts. Requer Bash 4.3 ou superior e funciona sem privilégios administrativos para instalação e uso básico.

## Instalação

```bash
./linux/install.sh
source ~/.bashrc
devhelp
```

O destino padrão é `~/.local/share/devshortcuts`. O instalador:

- copia a edição Linux para o escopo do usuário;
- mantém somente um bloco `DevShortcuts Linux` no `.bashrc`;
- preserva as demais linhas do perfil;
- cria um backup antes da alteração;
- substitui a instalação de forma transacional;
- aceita `--dry-run`, `--install-root` e `--profile`.

Para atualizar, execute novamente `./linux/install.sh` a partir do repositório.

Para desinstalar:

```bash
~/.local/share/devshortcuts/uninstall.sh
```

O desinstalador só remove diretórios que contenham o marcador de uma instalação válida.

## Comandos

Os nomes são os mesmos da edição PowerShell:

| Grupo | Quantidade | Comandos |
| --- | ---: | --- |
| Git | 11 | `gs`, `ga`, `gcom`, `gpush`, `gpull`, `glog`, `gb`, `gco`, `gdiff`, `gnew`, `ginit` |
| Docker | 10 | `dps`, `dpsa`, `dimg`, `dup`, `ddown`, `drestart`, `dlogs`, `dexec`, `dclean`, `dinit` |
| Ambiente | 5 | `env-new`, `env-edit`, `env-show`, `env-copy`, `env-check` |
| Desenvolvimento | 10 | `serve`, `deps`, `mkproj`, `pyvenv`, `port`, `dev-doctor`, `dev-run`, `dev-test`, `dev-lint`, `dev-format` |
| Sistema | 5 | `myip`, `flush-dns`, `sysinfo`, `recycle`, `path-edit` |
| Web | 5 | `dj-start`, `dj-app`, `flask-new`, `fastapi-new`, `api-test` |
| Dados | 4 | `jup`, `nb-new`, `csv-view`, `data-check` |
| Automação | 3 | `script-new`, `py-run`, `py-lint` |
| Machine Learning | 2 | `ml-env`, `ml-notebook` |
| Operações | 4 | `req-gen`, `req-freeze`, `deploy-check`, `gh-init` |
| Estudos | 4 | `study-new`, `py-version`, `py-upgrade`, `doc-search` |
| Ferramentas | 4 | `py-calc`, `py-json`, `py-encode`, `py-hash` |

Use `devhelp <grupo>` para listar um grupo. A contagem de 67 não inclui o próprio `devhelp`.

## Convenções Linux

As opções nomeadas usam dois hífens:

```bash
dclean --dry-run
dclean --force
port 8000 --kill
env-check --strict
fastapi-new minha_api --force
```

`dev-run`, `dev-test`, `dev-lint`, `dev-format` e `deps` respeitam os lockfiles encontrados. Um projeto que contém `pnpm-lock.yaml`, por exemplo, exige `pnpm`; não há troca silenciosa para `npm`.

`env-check` exibe somente nomes de variáveis e arquivos. Valores do `.env` não são enviados para a saída.

## Dependências

- Essenciais: Bash 4.3+, ferramentas GNU básicas e Python 3 para os utilitários Python.
- Conforme o comando: Git, Docker, Node.js, npm/pnpm/yarn, uv/Poetry/Pipenv, curl, `lsof` ou `ss`.
- Em Debian/Ubuntu, `pyvenv` pode exigir o pacote `python3-venv`.

`dev-doctor` mostra quais ferramentas estão disponíveis e diferencia falhas essenciais de dependências opcionais ausentes.

## Validação

```bash
bash -n linux/devshortcuts.sh linux/lib/*.sh linux/install.sh linux/uninstall.sh linux/tests/run.sh
shellcheck -x linux/devshortcuts.sh linux/lib/*.sh linux/install.sh linux/uninstall.sh linux/tests/run.sh
bash linux/tests/run.sh
```

A suíte usa diretórios temporários e não altera o perfil real do usuário.

