# Personal AI harness

[返回 Notion README 範例](README.md)

這個 Git 資料夾集中管理個人 Codex skills 與 agents。來源是 [Personal AI workspace](https://app.notion.com/p/40eb6099bc5d804892f1e6e62404dfbe) 頁面，以及原先安裝於 ~/.codex/skills 的七個 Matt Pocock productivity skills。

## 內容

- skills/personal-ai/explain-it、skills/personal-ai/task-dispatch：從 Notion 頁面逐檔整理，包含相依的格式與 Autopilot 文件。
- skills/matt-pocock/*：原先本機的七個 skill 資料夾，保留原檔。
- agents/Implementer.agent.md、agents/Verifier.agent.md：Notion 頁面的原稿。
- agents/codex/*.toml：依照 Codex 自訂 subagent 格式整理的版本。Codex 版 Implementer 的提交規則改為遵從主 agent 的要求，並移除 Copilot 共同作者標記。

## Windows 安裝

在 PowerShell 執行：

~~~powershell
pwsh -NoProfile -File D:\codex\harness\scripts\Install-Codex.ps1
~~~

腳本依 Notion README 範例的做法優先建立 junction。這台電腦的執行環境拒絕建立 junction，PowerShell 7 已改用目錄 symbolic link，Codex 讀取位置相同。每個 skill 各有一個連結：

| Codex 讀取位置 | 指向此 repo |
| --- | --- |
| ~/.agents/skills/explain-it、task-dispatch | skills/personal-ai/<skill> |
| ~/.codex/skills/<Matt skill> | skills/matt-pocock/<skill> |
| ~/.codex/agents | agents/codex |

既有的 ~/.agents/skills/grill-me 是另一份內容；腳本會保留它。Matt Pocock 版本透過原先的 ~/.codex/skills/grill-me 位置載入。腳本遇到非預期的既有路徑會停止，不會覆寫。

安裝後開啟新的 Codex chat/session。檢查 junction：

~~~powershell
Get-ChildItem $env:USERPROFILE\.agents\skills, $env:USERPROFILE\.codex\skills |
    Where-Object LinkType -in @('Junction', 'SymbolicLink') |
    Select-Object FullName, LinkType, Target
Get-Item $env:USERPROFILE\.codex\agents | Select-Object FullName, LinkType, Target
~~~

更新 skill 或 agent 原稿後，編輯此 repo 並提交 Git。新增或重新命名 skill 時重跑安裝腳本；agent TOML 的內容需跟原稿同步。此 repo 不包含 Notion README 範例中提到但頁面沒有提供的 MCP 與 instruction 設定。
