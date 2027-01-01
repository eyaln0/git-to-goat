# git-to-goat reminder. https://github.com/eyaln0/git-to-goat
# Loaded by your bashrc: a typed git says a goat line first, then runs the real git.
# Turn it off: export GOAT_QUIET=1
[[ $- == *i* ]] || return 0  # only terminals where a person types

_goat_command=${BASH_SOURCE[0]%/*}/../../bin/goat
function git {
    if [ -t 1 ] && [ -t 2 ] && [ -x "$_goat_command" ]; then
        # with this set, goat only says its line and never runs git
        _GOAT_TYPED_GIT=1 "$_goat_command" "$@"
    fi
    command git "$@"
}

# Tab completion for goat: the same as git's, loaded at the first Tab
function _goat_complete {
    local file
    for file in /usr/share/bash-completion/completions/git /usr/local/share/bash-completion/completions/git \
        /opt/homebrew/etc/bash_completion.d/git-completion.bash /usr/local/etc/bash_completion.d/git-completion.bash; do
        [ -r "$file" ] || continue
        . "$file"
        declare -F __git_complete >/dev/null || continue
        __git_complete goat __git_main
        return 124
    done
    complete -r goat
    return 124
}
complete -F _goat_complete goat
