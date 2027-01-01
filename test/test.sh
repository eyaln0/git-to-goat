#!/usr/bin/env bash
# Runs the personal install in a temporary home folder and checks it in real terminals. Changes nothing else.
set -u
SRC=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) || exit 1
command -v script >/dev/null || { echo "the script command is needed (package util-linux or bsdutils)"; exit 2; }
T=$(mktemp -d) || exit 1
trap 'rm -rf "$T"' EXIT
export HOME="$T/my home" TERM=xterm PATH="$T/my home/.local/bin:/usr/bin:/bin"
unset GOAT_QUIET
mkdir -p "$HOME" "$T/repo"
command git init -q "$T/repo" && cd "$T/repo" || exit 1
fails=0
is() { if [[ $2 == $3 ]]; then echo "ok    $1"; else echo "FAIL  $1: got [$2]"; fails=$((fails + 1)); fi; }
# what a person sees when typing $1 in a new terminal
term() { printf '%s\n' "$1" > "$T/typed"; script -qec "bash -ic '. \"$T/typed\"'" /dev/null < /dev/null 2>&1 | tr -d '\r' | sed 's/\x1b\[[0-9;]*m//g'; }
today=$(date +%F)

echo '# my bashrc' > "$T/dotfile"; ln -s "$T/dotfile" "$HOME/.bashrc"
is "install" "$("$SRC/install.sh" 2>&1)" "*Installed*"
"$SRC/install.sh" > /dev/null
is "one line in bashrc after two installs" "$(grep -c git-to-goat "$HOME/.bashrc")" 1
is "bashrc is still a symlink" "$(readlink "$HOME/.bashrc")" "$T/dotfile"

if [ "$(id -u)" != 0 ]; then
    mkdir "$HOME/.goat"
    for step in 1 3 6 10 15 20 30 45 46; do
        echo "$today $((step - 1))" > "$HOME/.goat/today"
        is "mood at $step" "$(term 'git status -s')" "🐐 ?*"
    done
    echo "2020-01-01 99" > "$HOME/.goat/today"; term 'git status -s' > /dev/null
    is "a new day starts at 1" "$(cut -d' ' -f1,2 "$HOME/.goat/today")" "$today 1"
    is "no line twice in a row" "$(term 'for i in $(seq 60); do git merge; done' | grep 🐐 | sed 's/[0-9]\+/N/g' | uniq -d | wc -l)" 0
    for at in 1 25 100 250 500 900 1400 2000 2800 3800 5000; do
        echo "$((at - 1)) 0 0" > "$HOME/.goat/total"
        is "rank at $at" "$(term 'goat --version')" "🐐 Promoted to *"
    done
    echo "9999 0 0" > "$HOME/.goat/total"
    is "a star at 10000" "$(term 'goat --version')" "*⭐*"
    echo "7 0 0" > "$HOME/.goat/total"; term 'goat --version; goat --version' > /dev/null
    is "a repeat within 10 seconds counts once" "$(cut -d' ' -f1 "$HOME/.goat/total")" 8
    # every built-in line must be readable: count them by hand and as goat reads them
    mkdir "$T/bin"; ln -s "$SRC/share" "$T/share"; sed '/^# speak/,$d' "$SRC/bin/goat" > "$T/bin/functions"
    is "every built-in line is valid" "$(STATE=/nope; . "$T/bin/functions"; load_conf; echo $((${#RANKS[@]} + ${#MOODS[@]} + ${#JOKES[@]} + ${#REPLIES[@]})))" "$(grep -cE '^[^#[]' "$SRC/share/git-to-goat/goat.conf")"
    conf=$HOME/.goat/goat.conf
    at() { echo "$(($1 - 1)) 0 0" > "$HOME/.goat/total"; term "goat ${2:---version}" | head -1; }
    typed() { echo "$today $(($1 - 1))" > "$HOME/.goat/today"; term "for i in \$(seq 20); do echo '$today $(($1 - 1))' > ~/.goat/today; $2; done" | grep 🐐 | sort -u; }
    printf '# mine\r\n[ranks]\r\n300|Top|Done.\r\n 7 | Intern Goat |  Eats | badges. \r\nbad line\nx | y | z\n0 | Zero | no\n50 | $(touch hacked) %%s \\n | `id`\n' > "$conf"
    is "own rank, next one in order" "$(at 7)" '🐐 Promoted to Intern Goat! Eats | badges. (next: $(touch hacked) %s \\n at 50)'
    is "goat.conf is never run" "$(at 50)$(ls "$T/repo")" '🐐 Promoted to $(touch hacked) %s \\n! `id` (next: Top at 300)'
    is "built-in ranks are replaced" "$(at 25)" "🐐 goat · Greatest Of All Tools"
    is "own top rank" "$(at 300)" "🐐 Promoted to Top! Done."
    is "own top rank gives stars" "$(at 900)" "🐐 Top ⭐⭐ That's 900 *"
    is "other sections stay built-in" "$(at 8 status)$(typed 300 'git status -s')" "🐐 goat · Checking on the herd🐐 ?*herd*"
    printf '[moods]\n9 | נהדר @N @CMD\n2 | two\n[jokes]\nreset --hard | hard\nreset | soft\n[replies]\ncommit --amend | rewritten\ncommit | saved\n' > "$conf"
    is "own mood with count and command, in Hebrew" "$(typed 5 'git status -s')" '🐐 נהדר 5 goat status'
    is "the lowest fitting mood" "$(typed 2 'git status -s')" '🐐 two'
    is "above the last mood" "$(typed 50 'git status -s')" '🐐 נהדר 50 goat status'
    is "own joke, two words" "$(typed 2 'git reset -q --hard')" '🐐 hard?🐐 two'
    is "own joke, one word" "$(typed 2 'git reset -q')" '🐐 soft?🐐 two'
    is "own reply, two words" "$(at 8 'commit --amend')" '🐐 goat · rewritten'
    is "own reply, one word" "$(at 8 'commit')" '🐐 goat · saved'
    is "a command without a reply" "$(at 8 'log')" '🐐 goat'
    echo 'nothing useful' > "$conf"
    is "a broken goat.conf falls back to the built-in lines" "$(at 25)" "🐐 Promoted to Goatling!*"
    rm "$conf"
    # a typed git must run the real git exactly once, whatever the terminal is
    mkdir "$T/fake"; printf '#!/bin/sh\necho run >> "%s/runs"\n' "$T" > "$T/fake/git"; chmod +x "$T/fake/git"
    for how in 'git push' 'TERM=dumb; git push' 'GOAT_QUIET=1; git push' 'git push | cat' 'goat push' 'TERM=dumb; goat push'; do
        : > "$T/runs"; term "PATH='$T/fake':\$PATH; $how" > /dev/null
        is "git runs once: $how" "$(wc -l < "$T/runs")" 1
    done
fi
is "exit code of git" "$(term 'git rev-parse -q --verify nope; echo "rc=$?"' | tail -1)" "rc=1"
is "exit code of goat" "$(term 'goat rev-parse -q --verify nope; echo "rc=$?"' | tail -1)" "rc=1"
is "options with spaces" "$(term 'goat config a.b "x  y *"; git config a.b' | tail -1)" "x  y \*"
is "pipe is silent" "$(term 'git --version | cat; goat --version | cat')" "git version*git version*"
is "GOAT_QUIET" "$(term 'export GOAT_QUIET=1; git --version; goat --version')" "git version*"
echo 'git --version' > "$T/a.sh"
is "script is silent" "$(script -qec "bash $T/a.sh" /dev/null < /dev/null | tr -d '\r')" "git version*"
is "goat in a cron-style run" "$(env -i HOME="$HOME" PATH="$PATH" goat --version 2>&1)" "git version*"

"$SRC/install.sh" --no-reminder > /dev/null
is "--no-reminder removes the line" "$(cat "$HOME/.bashrc")" "# my bashrc"
"$SRC/install.sh" > /dev/null; "$SRC/install.sh" --uninstall > /dev/null
is "uninstall restores bashrc" "$(cat "$HOME/.bashrc")" "# my bashrc"
is "uninstall leaves only the counters" "$(find "$HOME" -type f ! -path '*/.goat/*' | wc -l)" 0
echo '#!/bin/sh' > "$HOME/.local/bin/goat"; chmod +x "$HOME/.local/bin/goat"
is "another goat is left alone" "$("$SRC/install.sh" 2>&1)$(cat "$HOME/.local/bin/goat")" "STOP:*#!/bin/sh"

echo; if [ "$fails" = 0 ]; then echo "🐐 All good."; else echo "$fails failed"; exit 1; fi
