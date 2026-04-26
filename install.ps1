# Install script for vscode-settings
# Run this on any new machine to set up everything

param([switch]$Force)

$ErrorActionPreference = 'Stop'

# 1. Copy the VS Code extension
$extSrc  = Join-Path $PSScriptRoot 'extensions\copilot-json-to-md'
$extDest = Join-Path $env:USERPROFILE '.vscode\extensions\copilot-json-to-md'
if (Test-Path $extDest) {
    if ($Force) { Remove-Item $extDest -Recurse -Force }
    else { Write-Host "Extension already installed at $extDest (use -Force to overwrite)" -ForegroundColor Yellow }
}
if (-not (Test-Path $extDest)) {
    Copy-Item $extSrc $extDest -Recurse
    Write-Host "Extension installed to $extDest" -ForegroundColor Green
}

# 2. Copy the clipboard-to-md script
$scriptSrc  = Join-Path $PSScriptRoot 'scripts\clipboard-to-md.ps1'
$scriptDest = Join-Path $env:APPDATA 'Code\User\scripts\clipboard-to-md.ps1'
$scriptDir  = Split-Path $scriptDest
if (-not (Test-Path $scriptDir)) { New-Item $scriptDir -ItemType Directory -Force | Out-Null }
Copy-Item $scriptSrc $scriptDest -Force
Write-Host "Script installed to $scriptDest" -ForegroundColor Green

# 3. Merge keybindings
$kbSrc  = Join-Path $PSScriptRoot 'keybindings.json'
$kbDest = Join-Path $env:APPDATA 'Code\User\keybindings.json'
$newBindings = Get-Content $kbSrc -Raw | ConvertFrom-Json
if (Test-Path $kbDest) {
    $existing = Get-Content $kbDest -Raw | ConvertFrom-Json
} else {
    $existing = @()
}
# Add only bindings not already present
foreach ($b in $newBindings) {
    $found = $existing | Where-Object { $_.command -eq $b.command -and $_.key -eq $b.key }
    if (-not $found) { $existing += $b }
}
$existing | ConvertTo-Json -Depth 10 | Set-Content $kbDest -Encoding UTF8
Write-Host "Keybindings merged into $kbDest" -ForegroundColor Green

# 4. Append tomd to PowerShell profile
$profilePath = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'PowerShell\profile.ps1'
$snippet = Get-Content (Join-Path $PSScriptRoot 'powershell-profile-snippet.ps1') -Raw
if (-not (Test-Path $profilePath)) {
    New-Item (Split-Path $profilePath) -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null
    Set-Content $profilePath $snippet -Encoding UTF8
    Write-Host "Created PowerShell profile at $profilePath" -ForegroundColor Green
} elseif ((Get-Content $profilePath -Raw) -notmatch 'Convert-ClipboardToMarkdown') {
    Add-Content $profilePath "`n$snippet"
    Write-Host "Appended tomd to $profilePath" -ForegroundColor Green
} else {
    Write-Host "tomd already in profile" -ForegroundColor Yellow
}

Write-Host "`nDone! Restart VS Code to activate. Use Ctrl+Shift+M or type 'tomd' in terminal." -ForegroundColor Cyan
