# vscode-settings

Personal VS Code settings, extensions, and scripts portable across machines.

## What's Included

- **Copilot JSON to Markdown extension** — Ctrl+Shift+M converts Copilot's JSON clipboard format to readable Markdown in-place (works on unsaved tabs)
- **`tomd` terminal command** — clipboard-based converter for terminal workflows
- **Keybindings** — Ctrl+Shift+M mapped to the converter
- **PowerShell profile snippet** — adds `tomd` alias

## Setup on a New Machine

```powershell
git clone https://github.com/<your-username>/vscode-settings.git
cd vscode-settings
.\install.ps1
```

Restart VS Code after running the installer.

## Usage

- **Ctrl+Shift+M** — convert active tab from Copilot JSON to Markdown
- **`tomd`** in terminal — convert clipboard content from Copilot JSON to Markdown
