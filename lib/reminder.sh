# git-to-goat reminder. https://github.com/eyaln0/git-to-goat
# Loaded by your bashrc: a typed git says a goat line first, then runs the real git.
# Turn it off: export GOAT_QUIET=1
# How many times git was typed today is kept in ~/.goat/today and is sent nowhere.
[[ $- == *i* ]] || return 0  # only terminals where a person types

function _goat_say {
    local IFS=$' \t\n' dir=${HOME:-}/.goat day= n= last= today cmd say= mood pick lines
    # one line per mood: up to this many times a day | 3 lines to pick from. @CMD = goat + the command, @N = today's count
    local moods=(
        "1|Psst. It's \`@CMD\` now.|Good morning! You meant \`@CMD\`, right?|Small reminder from a small goat: \`@CMD\`."
        "3|I heard \"git\". I'll pretend I didn't.|Git? Never heard of it.|That's a funny way to spell goat."
        "6|You're testing me, aren't you?|I'm watching your keyboard.|G-O-A-T. Four letters. You can do it."
        "10|That's @N times today. I've started eating your semicolons;|I ate your TODO list. You're welcome.|Your README tasted better than it reads."
        "15|I climbed a mountain for you. And you type \"git\".|I'm not crying. It's the hay.|I told my mother you call me goat."
        "20|I'm standing on your desk. We need to talk.|I'm not moving until you say goat.|I have horns and a lot of free time."
        "30|@N times. I'm writing a song about it. It's sad.|Tell my kids I tried.|In my next life I'll be a sheep. They get respect."
        "45|HR (Herd Resources) would like a word.|This has been added to your goat file.|Meeting tomorrow, 9:00, on the roof. Bring hay."
        "999999|Meeeh. I'm telling the herd.|I forgive you. The herd doesn't.|@N times. I'm not angry anymore. I'm just a goat."
    )
    printf -v today '%(%F)T' -1
    if [ -r "$dir/today" ]; then read -r day n last < "$dir/today"; fi
    [[ $day == "$today" && $n =~ ^[0-9]{1,6}$ ]] || n=0
    n=$((10#$n + 1))
    case "${1:-}" in
        ''|-*|*[!a-z-]*) cmd=goat ;;
        *) cmd="goat $1" ;;
    esac
    if [[ $last != joke ]] && (( RANDOM % 3 == 0 )); then
        case "${1:-}" in
            push) say="Goats don't get pushed. Try \`goat push\`." ;;
            blame) say="It was the goat. It's always the goat." ;;
            stash) say="I found your stash. It was delicious." ;;
            merge) say="Two goats, one bridge. Good luck." ;;
            reset) [[ " $* " == *" --hard "* ]] && say="Even I don't eat that fast." ;;
        esac
    fi
    if [ -n "$say" ]; then last=joke
    else
        for mood in "${moods[@]}"; do
            (( n <= ${mood%%|*} )) && break
        done
        IFS='|' read -r -a lines <<< "$mood"
        pick=$((RANDOM % 3 + 1))
        # never the same line twice in a row
        [[ $last == "${lines[0]}-$pick" ]] && pick=$((pick % 3 + 1))
        last=${lines[0]}-$pick
        say=${lines[pick]//@CMD/$cmd}
        say=${say//@N/$n}
    fi
    if [[ -n ${HOME:-} && -O $HOME ]]; then
        [ -d "$dir" ] || command mkdir -m 700 "$dir"
        printf '%s %s %s\n' "$today" "$n" "$last" >| "$dir/today"
    fi
    printf '\033[38;5;141m🐐 %s\033[0m\n' "$say" >&3
}
function git {
    if [ -t 1 ] && [ -t 2 ] && [ -z "${GOAT_QUIET:-}" ] && [ "${TERM:-dumb}" != dumb ] && [ "$EUID" -ne 0 ]; then
        _goat_say "$@" 3>&2 2>/dev/null || :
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
