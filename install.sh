#!/bin/bash
# Install rebase.sh as a standalone `git-rebase` command.
#
#   ./install.sh        install or update
#   ./install.sh -u     uninstall
#
# Installs under ~/.local by default; set PREFIX to change that.

set -euo pipefail

SRC="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )/scripts"
PREFIX="${PREFIX:-$HOME/.local}"
BIN_DIR="$PREFIX/bin"
SHARE_DIR="$PREFIX/share/git-skills"
NAME="git-rebase"
TARGET="$BIN_DIR/$NAME"
MARKER="# installed by git-skills install.sh"

# refuse to touch a file at $TARGET that this script did not write
check_ownership() {
    if [ -e "$TARGET" ] && ! grep -qF "$MARKER" "$TARGET" 2>/dev/null; then
        echo "ERROR: $TARGET exists and was not installed by this script; leaving it alone" >&2
        exit 1
    fi
}

case "${1:-}" in
    "")
        ;;
    -u|--uninstall)
        check_ownership
        rm -f "$TARGET"
        rm -rf "$SHARE_DIR"
        echo "Removed $TARGET and $SHARE_DIR"
        exit 0
        ;;
    *)
        echo "Usage: $0 [-u|--uninstall]" >&2
        exit 1
        ;;
esac

check_ownership

# rebase.sh sources lib/ relative to itself, so the two are copied together
# and the command on PATH is a wrapper pointing at them
rm -rf "$SHARE_DIR"
mkdir -p "$BIN_DIR" "$SHARE_DIR"
cp -R "$SRC/rebase.sh" "$SRC/lib" "$SHARE_DIR/"
chmod +x "$SHARE_DIR/rebase.sh"

cat > "$TARGET" <<EOF
#!/bin/bash
$MARKER
GIT_SKILLS_CMD="$NAME" exec "$SHARE_DIR/rebase.sh" "\$@"
EOF
chmod +x "$TARGET"

echo "Installed $TARGET -> $SHARE_DIR/rebase.sh"

case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *) echo "Note: $BIN_DIR is not on your PATH. Add it with: export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac
