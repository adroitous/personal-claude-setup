# Install Claude Code hooks to ~/.claude/
# Run: powershell -File install.ps1

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$claudeDir = "$env:USERPROFILE\.claude"
$hooksDir = "$claudeDir\hooks"

# Create hooks directory
if (-not (Test-Path $hooksDir)) {
    New-Item -ItemType Directory -Path $hooksDir -Force | Out-Null
    Write-Host "Created $hooksDir"
}

# Copy hook scripts
Copy-Item "$scriptDir\hooks\notify.ps1" "$hooksDir\notify.ps1" -Force
Copy-Item "$scriptDir\hooks\session-timer.sh" "$hooksDir\session-timer.sh" -Force
Write-Host "Copied hook scripts to $hooksDir"

# Merge hooks into settings.json
$settingsPath = "$claudeDir\settings.json"
$newHooks = Get-Content "$scriptDir\settings.json" -Raw | ConvertFrom-Json

if (Test-Path $settingsPath) {
    $existing = Get-Content $settingsPath -Raw | ConvertFrom-Json
    # Merge hooks into existing settings
    $existing | Add-Member -NotePropertyName "hooks" -NotePropertyValue $newHooks.hooks -Force
    $existing | ConvertTo-Json -Depth 10 | Set-Content $settingsPath -Encoding UTF8
    Write-Host "Merged hooks into $settingsPath"
} else {
    $newHooks | ConvertTo-Json -Depth 10 | Set-Content $settingsPath -Encoding UTF8
    Write-Host "Created $settingsPath"
}

Write-Host ""
Write-Host "Done! Restart Claude Code for hooks to take effect."
Write-Host ""
Write-Host "What you get:"
Write-Host "  - Toast notification with project name + last message when Claude finishes (only if you're tabbed away)"
Write-Host "  - Toast when a background agent completes"
Write-Host "  - Warning after 10 min of agent runtime"
