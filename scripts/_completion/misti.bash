#!/usr/bin/env bash
# Tab-completion for the `misti` umbrella + every `misti-*` CLI.
#
# Source from your shell rc:
#     source /path/to/misti-ui/scripts/_completion/misti.bash
#
# Or wire it once per machine:
#     sudo install -m 644 misti.bash /etc/bash_completion.d/misti
#
# What it does:
#   - On the first word after `misti`, complete with the list of
#     subcommands (`mail`, `calendar`, ...).
#   - On subsequent words, complete with the subcommand's first-token
#     subcommands (`list`, `show`, ...) which we cache by parsing the
#     tool's own --help output. Updates lazily; refresh by running
#     `_misti_refresh_cache`.
#   - Same completion works for the individual `misti-foo` scripts.

_misti_scripts_dir() {
    # Resolve the scripts/ dir from the script that sources us. We assume
    # the user sourced the file directly out of scripts/_completion/.
    local self="${BASH_SOURCE[0]}"
    while [ -L "$self" ]; do self=$(readlink "$self"); done
    cd "$(dirname "$self")/.." && pwd
}

declare -A _MISTI_SUBS_CACHE=()

_misti_refresh_cache() {
    local dir="$(_misti_scripts_dir)"
    _MISTI_SUBS_CACHE=()
    # Prefer the project venv's Python so deps (bcrypt, sqlalchemy, ...)
    # resolve. Falls back to system `python3` for container installs.
    local py="$dir/../venv/bin/python"
    [ -x "$py" ] || py="$(command -v python3)"
    local f
    for f in "$dir"/misti-*; do
        [ -x "$f" ] || continue
        case "$f" in *.bak|*.pyc|*.pre-*) continue ;; esac
        local name="$(basename "$f")"
        local sub="${name#misti-}"
        local help_out
        help_out=$("$py" "$f" --help 2>/dev/null) || continue
        local commands
        commands=$(echo "$help_out" | grep -oE '\{[a-z0-9_,-]+\}' | head -1 \
            | tr -d '{}' | tr ',' ' ')
        _MISTI_SUBS_CACHE[$sub]="$commands"
    done
}

_misti_complete() {
    [ ${#_MISTI_SUBS_CACHE[@]} -eq 0 ] && _misti_refresh_cache

    local cur="${COMP_WORDS[COMP_CWORD]}"
    local cmd="${COMP_WORDS[0]}"

    # `misti <tab>` → list every subcommand
    if [ "$cmd" = "misti" ]; then
        if [ "$COMP_CWORD" -eq 1 ]; then
            local subs="${!_MISTI_SUBS_CACHE[@]} help"
            COMPREPLY=($(compgen -W "$subs" -- "$cur"))
            return 0
        fi
        # `misti foo <tab>` — complete with foo's own subcommands
        local sub="${COMP_WORDS[1]}"
        # `misti help <tab>` lists every subcommand
        if [ "$sub" = "help" ] && [ "$COMP_CWORD" -eq 2 ]; then
            COMPREPLY=($(compgen -W "${!_MISTI_SUBS_CACHE[*]}" -- "$cur"))
            return 0
        fi
        if [ "$COMP_CWORD" -eq 2 ]; then
            COMPREPLY=($(compgen -W "${_MISTI_SUBS_CACHE[$sub]}" -- "$cur"))
            return 0
        fi
        return 0
    fi

    # Direct `misti-foo <tab>` (no umbrella)
    local sub="${cmd#misti-}"
    if [ "$COMP_CWORD" -eq 1 ]; then
        COMPREPLY=($(compgen -W "${_MISTI_SUBS_CACHE[$sub]}" -- "$cur"))
        return 0
    fi
}

# Register the completion for every misti-* script + the umbrella.
complete -F _misti_complete misti
for f in "$(_misti_scripts_dir)"/misti-*; do
    [ -x "$f" ] || continue
    case "$f" in *.bak|*.pyc|*.pre-*) continue ;; esac
    complete -F _misti_complete "$(basename "$f")"
done
