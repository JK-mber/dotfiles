# ls modifications
alias ll='ls -ghl --color=auto'
alias la='ls -gha --color=auto'
alias lla='ls -glha --color=auto'
alias lr='ls -R | grep ":$" | sed -e '\''s/:$//'\'' -e '\''s/[^-][^\/]*\//--/g'\'' -e '\''s/^/   /'\'' -e '\''s/-/|/'\'' | less'

# grep
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'

# git aliases
alias g='git'

# Fix git lfs files
alias fixlfs="git lfs uninstall && sleep 2 && git reset --hard && sleep 2 && git lfs install --force && sleep 2 && git lfs pull && git reset --hard && echo 'Finished fixing lfs ¯\_(ツ)_/¯'"
alias fixgit="fixlfs && git submodule update --recursive && git clean -ffdx && echo 'Git is now all nice and shiny ¯\_(ツ)_/¯'"


#print time elapsed for dog commands
TIMEFORMAT='Elapsed time: %2lR'
# alias dog='time dog -it'


# fix fucked up vscode server
alias wipevscodeserver="kill -9 \"ps ax | grep 'out/vs/server/main.js' | grep -v grep | awk '{print \$1}'\" |\
                        kill -9 \"ps ax | grep 'watcherService' | grep -v grep | awk '{print \$1}'\" |\
                        rm -rf \$HOME/.vscode-server |\
                        echo 'Finished wiping that vscode server stuff..'"

# Open eclipseg (and add LD_LIBRARY_PATH)
alias eclipseg="/scratch/tools/gearbox/eclipseg/eclipse-for-gearbox-4.16.0-jre8u202/eclipse"

# Shortcut for cd into algorithm/idsp
alias cdi='repo=$(git rev-parse --show-toplevel 2>/dev/null) && cd "$repo/algorithm/idsp"'

# Just alias
alias j="just"

alias mylocalhost="pwd > /scratch/wd.tmp && ssh -t localhost 'cd \$(cat /scratch/wd.tmp); rm /scratch/wd.tmp; bash -l'"

# Nix
alias nix-search="nix --extra-experimental-features \"nix-command flakes\" search nixpkgs $1"

#docker
alias wipedocker="docker rm -f \$(docker ps -aq) && docker rmi -f \$(docker images -q) && echo 'Finished wiping docker containers and images..'"

# copilot cli
alias c="copilot"

# start vnc server
alias jkvncserver="uidvncportstart"

# tmux aliases for attaching, creating, and listing sessions
alias tls='tmux list-sessions'

_tmux_session_names() {
    tmux list-sessions -F '#S' 2>/dev/null
}

ta() {
    local target="$1"
    local matches=()
    local session

    if [[ -z "$target" ]]; then
        tls
        return
    fi

    if tmux has-session -t "$target" 2>/dev/null; then
        tmux attach-session -t "$target"
        return
    fi

    while IFS= read -r session; do
        [[ "$session" == "$target"* ]] && matches+=("$session")
    done < <(_tmux_session_names)

    if [[ ${#matches[@]} -eq 1 ]]; then
        tmux attach-session -t "${matches[0]}"
        return
    fi

    if [[ ${#matches[@]} -eq 0 ]]; then
        tmux new-session -A -s "$target"
        return
    fi

    echo "Multiple tmux sessions match: $target" >&2
    printf '  %s\n' "${matches[@]}" >&2
    return 1
}

_tmux_session_complete() {
    local current_word="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=( $(compgen -W "$(_tmux_session_names)" -- "$current_word") )
}

complete -F _tmux_session_complete ta
