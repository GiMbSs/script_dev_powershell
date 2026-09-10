# Changelog

## Linux 1.0.0

- Edição Bash com paridade dos 67 atalhos públicos da versão PowerShell.
- Adaptações nativas para virtualenv em `bin/activate`, portas via `lsof`/`ss`, cache DNS, informações do sistema, lixeira e perfil `.bashrc`.
- Instalação e remoção idempotentes no escopo do usuário, com backups, rollback e marcador de segurança.
- Testes sem dependência de framework, incluindo ambiente virtual real, geradores, dispatch por lockfile e proteção contra vazamento de valores `.env`.
- Gate Linux com `bash -n`, ShellCheck e suíte funcional no CI.

## 2.3.0

- Novo `dev-doctor` para diagnosticar ferramentas, repositório, virtualenv, PATH e permissões.
- Novos `dev-run`, `dev-test`, `dev-lint` e `dev-format`, com seleção por lockfile e falha explícita quando o gerenciador esperado não existe.
- Novo `env-check` para comparar `.env` e `.env.example`, detectar placeholders, duplicatas e possíveis segredos rastreados sem exibir valores.
- Cobertura Pester ampliada para os novos fluxos em Windows PowerShell 5.1 e PowerShell 7.

## 2.2.0

- Migração da implementação para módulo PowerShell com manifesto e exports explícitos.
- Instalação e remoção idempotentes, com bloco delimitado, backup, rollback e `-WhatIf`.
- Correções em `dinit`, `gpush`, `gpull`, virtualenv, `ml-env` e `py-calc`.
- Confirmação e simulação para limpeza Docker, lixeira e encerramento de processos.
- Proteção contra sobrescrita nos principais geradores.
- Mascaramento ampliado de credenciais e CORS seguro no template FastAPI.
- Validação de exit codes, relatório estruturado em `deploy-check` e seleção real de hash.
- Testes Pester, PSScriptAnalyzer e CI para PowerShell 5.1 e 7.
