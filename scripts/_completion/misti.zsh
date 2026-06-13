#compdef misti misti-backup misti-calendar misti-contacts misti-cookbook misti-docs misti-gallery misti-mail misti-mcp misti-memory misti-notes misti-personal misti-preset misti-research misti-sessions misti-signature misti-skills misti-tasks misti-theme misti-webhook
# Zsh tab-completion for the misti umbrella + sub-CLIs.
#
# Drop in any directory on $fpath, e.g.:
#     fpath=(/path/to/misti-ui/scripts/_completion $fpath)
#     autoload -U compinit; compinit
#
# Then `misti <tab>` completes subcommands; `misti mail <tab>`
# completes mail subcommands; `misti-mail <tab>` works the same.

_misti_scripts_dir() {
    local self="${(%):-%x}"
    while [[ -L "$self" ]]; do self="$(readlink "$self")"; done
    cd "${self:h}/.." && pwd
}

typeset -gA _misti_subs

_misti_refresh() {
    _misti_subs=()
    local dir="$(_misti_scripts_dir)"
    local py="$dir/../venv/bin/python"
    [[ -x "$py" ]] || py="$(command -v python3)"
    local f sub help_out commands
    for f in "$dir"/misti-*; do
        [[ -x "$f" ]] || continue
        case "$f" in
            *.bak|*.pyc|*.pre-*) continue ;;
        esac
        sub="${${f:t}#misti-}"
        help_out=$("$py" "$f" --help 2>/dev/null) || continue
        commands=$(echo "$help_out" | grep -oE '\{[a-z0-9_,-]+\}' | head -1 \
            | tr -d '{}' | tr ',' ' ')
        _misti_subs[$sub]="$commands"
    done
}

_misti() {
    [[ ${#_misti_subs} -eq 0 ]] && _misti_refresh

    local cmd="${words[1]}"

    if [[ "$cmd" == "misti" ]]; then
        if (( CURRENT == 2 )); then
            local -a subs=(${(k)_misti_subs} help)
            _describe 'subcommand' subs
            return
        fi
        local sub="${words[2]}"
        if [[ "$sub" == "help" ]] && (( CURRENT == 3 )); then
            local -a subs=(${(k)_misti_subs})
            _describe 'subcommand' subs
            return
        fi
        if (( CURRENT == 3 )); then
            local -a sc=(${(s/ /)_misti_subs[$sub]})
            _describe 'command' sc
            return
        fi
        return
    fi

    # misti-foo <tab>
    local sub="${cmd#misti-}"
    if (( CURRENT == 2 )); then
        local -a sc=(${(s/ /)_misti_subs[$sub]})
        _describe 'command' sc
        return
    fi
}

_misti "$@"
