#!/usr/bin/env bash
set -euo pipefail

install_root=${HOME}/.local/share/devshortcuts
profile_path=${HOME}/.bashrc
dry_run=0

usage() {
    printf '%s\n' 'Uso: ./linux/install.sh [--install-root CAMINHO] [--profile CAMINHO] [--dry-run]'
}

while (($#)); do
    case $1 in
        --install-root) install_root=${2:?valor ausente para --install-root}; shift ;;
        --profile) profile_path=${2:?valor ausente para --profile}; shift ;;
        --dry-run) dry_run=1 ;;
        --help|-h) usage; exit 0 ;;
        *) printf 'Opcao desconhecida: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

case $install_root in ''|/|"$HOME") printf 'Diretorio de instalacao inseguro: %s\n' "$install_root" >&2; exit 2 ;; esac
case $profile_path in '') printf 'Perfil vazio nao e permitido.\n' >&2; exit 2 ;; esac

source_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
[[ -f $source_root/devshortcuts.sh && -d $source_root/lib ]] || { printf 'Arquivos Linux incompletos em %s\n' "$source_root" >&2; exit 1; }

block_start='# >>> DevShortcuts Linux >>>'
block_end='# <<< DevShortcuts Linux <<<'
printf -v source_line 'source %q' "$install_root/devshortcuts.sh"

if ((dry_run)); then
    printf 'Instalaria em: %s\nAtualizaria o perfil: %s\nLinha gerenciada: %s\n' "$install_root" "$profile_path" "$source_line"
    exit 0
fi

install_parent=$(dirname -- "$install_root")
profile_parent=$(dirname -- "$profile_path")
mkdir -p -- "$install_parent" "$profile_parent"
timestamp=$(date +%Y%m%d-%H%M%S)
stage_dir=$(mktemp -d "${install_parent}/.devshortcuts-stage.XXXXXX")
profile_temp=$(mktemp "${profile_parent}/.devshortcuts-profile.XXXXXX")
install_backup=''
profile_backup=''
profile_existed=0
completed=0

rollback() {
    local status=$?
    if ((completed == 0)); then
        rm -rf -- "$stage_dir" 2>/dev/null || true
        rm -f -- "$profile_temp" 2>/dev/null || true
        if [[ -n $install_backup && -d $install_backup ]]; then
            rm -rf -- "$install_root" 2>/dev/null || true
            mv -- "$install_backup" "$install_root" 2>/dev/null || true
        fi
        if ((profile_existed)) && [[ -n $profile_backup && -f $profile_backup ]]; then
            cp -- "$profile_backup" "$profile_path" 2>/dev/null || true
        elif ((profile_existed == 0)); then
            rm -f -- "$profile_path" 2>/dev/null || true
        fi
    fi
    exit "$status"
}
trap rollback EXIT

cp -R -- "$source_root/." "$stage_dir/"
printf 'DevShortcuts Linux %s\n' '1.0.0' >"$stage_dir/.devshortcuts-linux-install"
chmod 755 "$stage_dir/devshortcuts.sh" "$stage_dir/install.sh" "$stage_dir/uninstall.sh"

if [[ -f $profile_path ]]; then
    profile_existed=1
    profile_backup="${profile_path}.devshortcuts-${timestamp}.bak"
    cp -- "$profile_path" "$profile_backup"
    awk -v start="$block_start" -v end="$block_end" '
        $0 == start { skip = 1; next }
        $0 == end { skip = 0; next }
        !skip { print }
    ' "$profile_path" >"$profile_temp"
else
    : >"$profile_temp"
fi

while [[ -s $profile_temp ]] && [[ $(tail -c 1 "$profile_temp" | wc -l) -eq 0 ]]; do printf '\n' >>"$profile_temp"; done
printf '\n%s\n%s\n%s\n' "$block_start" "$source_line" "$block_end" >>"$profile_temp"

if [[ -e $install_root ]]; then
    install_backup=$(mktemp -d "${install_parent}/.devshortcuts-backup.XXXXXX")
    rmdir "$install_backup"
    mv -- "$install_root" "$install_backup"
fi
mv -- "$stage_dir" "$install_root"
mv -- "$profile_temp" "$profile_path"
completed=1
trap - EXIT
[[ -z $install_backup ]] || rm -rf -- "$install_backup"

printf '\nDevShortcuts Linux instalado em %s\n' "$install_root"
printf 'Perfil atualizado: %s\n' "$profile_path"
printf 'Reabra o terminal ou execute: source %q\n\n' "$profile_path"
