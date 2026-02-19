#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

INSTALL_DIR="$HOME/bin"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo -e "${CYAN}Installing csync...${NC}"

# Create ~/bin if it doesn't exist
mkdir -p "$INSTALL_DIR"

# Copy the script
cp "$SCRIPT_DIR/csync" "$INSTALL_DIR/csync"
chmod +x "$INSTALL_DIR/csync"

# Check if ~/bin is in PATH
if ! echo "$PATH" | tr ':' '\n' | grep -q "$INSTALL_DIR"; then
  SHELL_NAME="$(basename "$SHELL")"
  case "$SHELL_NAME" in
    zsh)  RC_FILE="$HOME/.zshrc" ;;
    bash) RC_FILE="$HOME/.bashrc" ;;
    *)    RC_FILE="$HOME/.profile" ;;
  esac
  echo 'export PATH="$HOME/bin:$PATH"' >> "$RC_FILE"
  echo -e "Added ~/bin to PATH in $RC_FILE"
  echo -e "Run: source $RC_FILE"
fi

# Initialize config if it doesn't exist
if [[ ! -f "$HOME/.csync.conf" ]]; then
  "$INSTALL_DIR/csync" init
fi

echo ""
echo -e "${GREEN}Installed successfully.${NC}"
echo ""
echo "Next steps:"
echo "  1. Edit ~/.csync.conf and set your SSH host"
echo "  2. Add projects: csync add <project-name>"
echo "  3. Push to remote: csync push"
