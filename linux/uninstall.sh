#!/usr/bin/env bash
set -euo pipefail

install_root=${HOME}/.local/share/devshortcuts
profile_path=${HOME}/.bashrc
dry_run=0
force=0

usage() {
    printf '%s\n' 'Uso: uninstall.sh [--install-root CAMINHO] [--profile CAMINHO] [--force] [--dry-run]'
}

while (($#)); do
    case $1 in
        --install-root) install_root=${2:?valor ausente para --install-root}; shift ;;
        --profile) profile_path=${2:?valor ausente para --profile}; shift ;;
        --dry-run) dry_run=1 ;;
        --force) force=1 ;;
        --help|-h) usage; exit 0 ;;
        *) printf 'Opcao desconhecida: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

case $install_root in ''|/|"$HOME") printf 'Diretorio de instalacao inseguro: %s\n' "$install_root" >&2; exit 2 ;; esac

if ((dry_run)); then
    printf 'Removeria o bloco de: %s\nRemoveria o diretorio: %s\n' "$profile_path" "$install_root"
    exit 0
fi

if ((force == 0)); then
    read -r -p 'Remover DevShortcuts Linux? [s/N] ' answer
    [[ $answer == [sS] || $answer == [sS][iI][mM] ]] || { printf 'Cancelado.\n'; exit 1; }
fi

block_start='# >>> DevShortcuts Linux >>>'
block_end='# <<< DevShortcuts Linux <<<'
timestamp=$(date +%Y%m%d-%H%M%S)

if [[ -f $profile_path ]]; then
    profile_backup="${profile_path}.devshortcuts-${timestamp}.bak"
    profile_temp=$(mktemp "$(dirname -- "$profile_path")/.devshortcuts-profile.XXXXXX")
    cp -- "$profile_path" "$profile_backup"
    awk -v start="$block_start" -v end="$block_end" '
        $0 == start { skip = 1; next }
        $0 == end { skip = 0; next }
        !skip { print }
    ' "$profile_path" >"$profile_temp"
    mv -- "$profile_temp" "$profile_path"
    printf 'Bloco removido do perfil: %s\n' "$profile_path"
fi

if [[ -d $install_root && ! -f $install_root/.devshortcuts-linux-install ]]; then
    printf 'Recusa de seguranca: %s nao parece uma instalacao do DevShortcuts.\n' "$install_root" >&2
    exit 1
fi

if [[ -d $install_root ]]; then
    rm -rf -- "$install_root"
    printf 'Diretorio removido: %s\n' "$install_root"
else
    printf 'Diretorio nao encontrado: %s\n' "$install_root"
fi
