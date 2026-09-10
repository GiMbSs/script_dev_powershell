#!/usr/bin/env bash
# DevShortcuts Linux 1.0.0 - carregador principal para Bash 4.3+

if [[ -n ${DEVSHORTCUTS_LINUX_LOADED:-} ]]; then
    return 0 2>/dev/null || exit 0
fi

DEVSHORTCUTS_LINUX_LOADED=1
DEVSHORTCUTS_LINUX_VERSION=1.0.0

_ds_linux_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
for _ds_linux_library in core git-docker generators; do
    # shellcheck source=/dev/null
    source "${_ds_linux_root}/lib/${_ds_linux_library}.sh"
done
unset _ds_linux_library

