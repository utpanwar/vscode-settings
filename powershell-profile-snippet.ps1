# Convert Copilot JSON clipboard to rendered Markdown in VS Code
function Convert-ClipboardToMarkdown {
    & "$env:APPDATA\Code\User\scripts\clipboard-to-md.ps1"
}
Set-Alias -Name tomd -Value Convert-ClipboardToMarkdown
