#!/usr/bin/env bash
# dotfiles install.sh
# 建立 symlink，讓 ~/.claude 設定指向這個 repo

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "📂 Dotfiles 路徑: $DOTFILES_DIR"

# ── Claude Code ───────────────────────────────────────────────
mkdir -p ~/.claude

link() {
  local src="$1"
  local dst="$2"
  if [ -L "$dst" ]; then
    echo "  🔗 已是 symlink，略過: $dst"
  elif [ -f "$dst" ]; then
    echo "  📦 備份舊檔: $dst → ${dst}.bak"
    mv "$dst" "${dst}.bak"
    ln -s "$src" "$dst"
    echo "  ✅ 建立 symlink: $dst"
  else
    ln -s "$src" "$dst"
    echo "  ✅ 建立 symlink: $dst"
  fi
}

echo ""
echo "🔧 設定 Claude Code..."
link "$DOTFILES_DIR/claude/settings.json"        ~/.claude/settings.json
link "$DOTFILES_DIR/claude/statusline-command.sh" ~/.claude/statusline-command.sh
chmod +x ~/.claude/statusline-command.sh

echo ""
echo "🔧 設定 Zsh..."
link "$DOTFILES_DIR/zsh/.zshrc"   ~/.zshrc
link "$DOTFILES_DIR/zsh/.zprofile" ~/.zprofile

echo ""
echo "✅ 安裝完成！"
echo ""
echo "提醒："
echo "  - settings.local.json（權限白名單）不在 repo 裡，需各裝置自行設定"
echo "  - 修改設定後記得 git commit & push"
echo "  - 新裝置 source ~/.zshrc 或重開 terminal 讓 zsh 設定生效"
