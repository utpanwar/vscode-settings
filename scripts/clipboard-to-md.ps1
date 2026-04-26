$raw = Get-Clipboard -Raw
$text = $null

# Use .NET System.Text.Json for reliable parsing of any size JSON
try {
    $doc = [System.Text.Json.JsonDocument]::Parse($raw)
    $root = $doc.RootElement
    if ($root.ValueKind -eq [System.Text.Json.JsonValueKind]::Array) {
        $parts = @()
        foreach ($item in $root.EnumerateArray()) {
            try { $parts += $item.GetProperty("content").GetString() } catch {}
        }
        $text = $parts -join "`r`n"
    } elseif ($root.ValueKind -eq [System.Text.Json.JsonValueKind]::Object) {
        try { $text = $root.GetProperty("content").GetString() } catch {}
    }
    $doc.Dispose()
} catch {}

if (-not $text) { $text = $raw }

$f = Join-Path $env:TEMP 'copilot-clipboard.md'
Set-Content -Path $f -Value $text -Encoding UTF8
Set-Clipboard -Value $text
Write-Host "Converted ($($text.Length) chars). Paste with Ctrl+V or open: $f" -ForegroundColor Green
