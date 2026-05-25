# twcomet dotfiles

個人工具設定，用 symlink 方式管理，支援跨裝置同步。

## 包含內容

| 路徑 | 說明 |
|------|------|
| `claude/settings.json` | Claude Code 設定（statusLine、theme、plugins） |
| `claude/statusline-command.sh` | Claude Code 底部狀態列腳本 |

> **不含**：`~/.claude/settings.local.json`（各裝置的權限白名單，含裝置特定路徑）

## 安裝（新裝置）

```bash
git clone https://github.com/twcomet/dotfiles.git ~/dotfiles
cd ~/dotfiles
bash install.sh
```

## 更新設定後推送

```bash
cd ~/dotfiles
git add -A
git commit -m "update config"
git push
```

## Status Line 說明

Claude Code 底部顯示：
```
⚡ 模型名稱  ████░░░░░░  14%  |  3H32m 18%  |  68H32m 45%
git-branch  |  session-name
```

- 彩色方塊：context 使用率（綠→黃→紅）
- 第一組時間：5小時 rate limit
- 第二組時間：7天 rate limit
