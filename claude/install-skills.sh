#!/usr/bin/env bash
# Install every skill in claude/skills.list into ~/.claude/skills.
#   ./claude/install-skills.sh          install
#   ./claude/install-skills.sh update   install, then update npx skills to the latest version
# Safe to rerun: links are refreshed, and folders you made by hand are left alone.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LIST="$DOTFILES/claude/skills.list"
DEST="$HOME/.claude/skills"
MODE="${1:-install}"

mkdir -p "$DEST"

need_npx() {
  command -v npx >/dev/null || { echo "npx not found: install Node first (brew install node / dnf install nodejs)"; exit 1; }
}

while read -r kind name src _; do
  [[ -z "${kind:-}" || "$kind" == \#* ]] && continue
  case "$kind" in
    local)
      path="$DOTFILES/$src"
      link="$DEST/$name"
      if [[ ! -f "$path/SKILL.md" ]]; then
        echo "skip   $name: no SKILL.md in $path"
      elif [[ -e "$link" && ! -L "$link" ]]; then
        echo "skip   $name: $link exists and is not a symlink; move it first"
      else
        ln -sfn "$path" "$link"
        echo "linked $name -> $path"
      fi
      ;;
    npx)
      need_npx
      # cd home so the skills CLI never mistakes the dotfiles repo for a project
      (cd "$HOME" && npx -y skills add "$src" --global --agent claude-code --skill "$name" -y)
      ;;
    *)
      echo "skip   $name: unknown kind '$kind'"
      ;;
  esac
done < "$LIST"

if [[ "$MODE" == "update" ]]; then
  need_npx
  (cd "$HOME" && npx -y skills update --global -y)
fi
