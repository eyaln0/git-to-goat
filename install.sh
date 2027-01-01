#!/usr/bin/env bash
# git-to-goat installer. It never changes git itself, and never overwrites a file it did not create.
#   ./install.sh                  only for you, no root needed
#   sudo ./install.sh --system    for every user on this computer
#   --no-reminder                 only the goat command, a typed git stays silent
#   --uninstall                   remove it again (add --system if you installed it that way)
set -u
SRC=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
MARK='# git-to-goat'
system=0 reminder=1 uninstall=0
for arg in "$@"; do
    case "$arg" in
        --system) system=1 ;;
        --no-reminder) reminder=0 ;;
        --uninstall) uninstall=1 ;;
        *) sed -n '2,6s/^# \{0,1\}//p' "$0"; [ "$arg" = --help ]; exit ;;
    esac
done

die() { echo "STOP: $*" >&2; exit 1; }
ours() { [ -f "$1" ] && [ ! -L "$1" ] && head -2 "$1" | grep -q "^$MARK"; }

(( BASH_VERSINFO[0] * 100 + BASH_VERSINFO[1] >= 403 )) || die "bash 4.3 or newer is needed, this is $BASH_VERSION"
command -v git >/dev/null || die "git not found. A goat needs something to eat."

if (( system )); then
    [ "$(id -u)" = 0 ] || die "run with sudo for --system"
    PREFIX=/usr/local RC=/etc/bash.bashrc
    [ -f "$RC" ] || RC=/etc/bashrc
    [ -f "$RC" ] || (( ! reminder )) || die "no /etc/bash.bashrc or /etc/bashrc here, use --no-reminder"
else
    [ -n "${HOME:-}" ] || die "HOME is not set"
    PREFIX=$HOME/.local RC=$HOME/.bashrc
fi
BIN=$PREFIX/bin SHARE=$PREFIX/share/git-to-goat
FILES=(bin/goat share/git-to-goat/goat.conf share/git-to-goat/reminder.sh)
BACKUP=$RC.before-goat
printf -v quoted '%q' "$SHARE/reminder.sh"
RC_LINE="if [ -r $quoted ]; then . $quoted; fi $MARK"

# The bashrc is written in place, so a symlink (dotfiles) and its permissions stay as they are.
has_line() { [ -f "$RC" ] && grep -qxF "$RC_LINE" "$RC"; }
remove_line() {
    local rest
    has_line || return 0
    rest=$(grep -vxF "$RC_LINE" "$RC"; echo x)
    printf '%s' "${rest%x}" > "$RC" || die "cannot write $RC"
    if cmp -s "$RC" "$BACKUP"; then rm -f "${BACKUP:?}"; fi
}
add_line() {
    has_line && return
    if [ -f "$RC" ]; then
        cp -p "$RC" "$BACKUP" || die "no backup, $RC not changed"
        [ -z "$(tail -c1 "$RC")" ] || echo >> "$RC"
    fi
    echo "$RC_LINE" >> "$RC" || die "cannot write $RC"
}

for file in "${FILES[@]}"; do
    path=$PREFIX/$file
    [ ! -e "$path" ] && [ ! -L "$path" ] || ours "$path" || die "$path exists and is not ours"
done

if (( uninstall )); then
    remove_line
    for file in "${FILES[@]}"; do rm -f "${PREFIX:?}/${file:?}"; done
    rmdir "$SHARE" 2>/dev/null
    echo "The goat has left. git is git again in new terminals."
    echo "Your ranks are still in ~/.goat. Delete that folder to forget them."
    exit 0
fi

while read -r other; do
    ours "$other" || die "another goat command already lives here: $other"
done < <(type -aP goat)

mkdir -p "$BIN" "$SHARE" || die "cannot create $BIN and $SHARE"
for file in "${FILES[@]}"; do
    mode=644; [ "$file" != bin/goat ] || mode=755
    install -m "$mode" "$SRC/$file" "$PREFIX/$file" || die "cannot write $PREFIX/$file"
done
if (( reminder )); then add_line; else remove_line; fi
echo "🐐 Installed $BIN/goat"
case ":$PATH:" in
    *":$BIN:"*) ;;
    *) echo "   $BIN is not in your PATH yet. Add this to $RC:"; echo "   export PATH=\"$BIN:\$PATH\"" ;;
esac
echo "   Open a new terminal and type: goat status"
