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

(( BASH_VERSINFO[0] * 100 + BASH_VERSINFO[1] >= 402 )) || die "bash 4.2 or newer is needed, this is $BASH_VERSION"
command -v git >/dev/null || die "git not found. A goat needs something to eat."

if (( system )); then
    [ "$(id -u)" = 0 ] || die "run with sudo for --system"
    BIN=/usr/local/bin LIB=/usr/local/lib/git-to-goat
    if [ -f /etc/bash.bashrc ]; then RC=/etc/bash.bashrc; else RC=/etc/bashrc; fi
    [ -f "$RC" ] || (( ! reminder )) || die "no /etc/bash.bashrc or /etc/bashrc here, use --no-reminder"
else
    [ -n "${HOME:-}" ] || die "HOME is not set"
    BIN=$HOME/.local/bin LIB=$HOME/.local/share/git-to-goat RC=$HOME/.bashrc
fi
TARGET=$BIN/goat
REMINDER=$LIB/reminder.sh
BACKUP=$RC.before-goat
printf -v quoted '%q' "$REMINDER"
RC_LINE="if [ -r $quoted ]; then . $quoted; fi $MARK"
rc_has_line() { [ -f "$RC" ] && grep -qxF "$RC_LINE" "$RC"; }

# The bashrc is written in place, so a symlink (dotfiles) and its permissions stay as they are.
reminder_off() {
    local rest
    if rc_has_line; then
        rest=$(grep -vxF "$RC_LINE" "$RC"; echo x)
        printf '%s' "${rest%x}" > "$RC" || die "cannot write $RC"
        if cmp -s "$RC" "$BACKUP"; then rm -f "$BACKUP"; fi
    fi
    if ours "$REMINDER"; then rm -f "$REMINDER"; rmdir "$LIB" 2>/dev/null; fi
    return 0
}

reminder_on() {
    mkdir -p "$LIB" && install -m 644 "$SRC/lib/reminder.sh" "$REMINDER" || die "cannot write $REMINDER"
    rc_has_line && return
    if [ -f "$RC" ]; then
        cp -p "$RC" "$BACKUP" || die "no backup, $RC not changed"
        [ -z "$(tail -c1 "$RC")" ] || echo >> "$RC"
    fi
    echo "$RC_LINE" >> "$RC" || die "cannot write $RC"
}

if (( uninstall )); then
    reminder_off
    if ours "$TARGET"; then rm -f "$TARGET"; echo "The goat has left. git is git again in new terminals."
    elif [ -e "$TARGET" ]; then die "$TARGET is not ours, left alone"
    else echo "No goat here."; fi
    echo "Your ranks are still in ~/.goat. Delete that folder to forget them."
    exit 0
fi

[ ! -e "$TARGET" ] && [ ! -L "$TARGET" ] || ours "$TARGET" || die "$TARGET exists and is not ours"
[ ! -e "$REMINDER" ] || ours "$REMINDER" || die "$REMINDER exists and is not ours"
while read -r other; do
    [ "$other" -ef "$TARGET" ] || ours "$other" || die "another goat command already lives here: $other"
done < <(type -aP goat)

mkdir -p "$BIN" && install -m 755 "$SRC/bin/goat" "$TARGET" || die "cannot write $TARGET"
if (( reminder )); then reminder_on; else reminder_off; fi
echo "🐐 Installed $TARGET"
case ":$PATH:" in
    *":$BIN:"*) ;;
    *) echo "   $BIN is not in your PATH yet. Add this to $RC:"; echo "   export PATH=\"$BIN:\$PATH\"" ;;
esac
echo "   Open a new terminal and type: goat status"
