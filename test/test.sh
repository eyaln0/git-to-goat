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
