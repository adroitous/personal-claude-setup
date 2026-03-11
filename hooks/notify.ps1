# Claude Code notification - Windows 11 toast via notification center
# Only notifies if the terminal is NOT the foreground window (user is away)
param([string]$Message = "", [switch]$Force)

# --- Check if terminal is focused (skip notification if user is already looking) ---
if (-not $Force) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public class FgWindow {
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll", CharSet=CharSet.Unicode)]
    public static extern int GetWindowText(IntPtr hWnd, StringBuilder text, int count);
    public static string GetTitle() {
        var sb = new StringBuilder(256);
        GetWindowText(GetForegroundWindow(), sb, 256);
        return sb.ToString();
    }
}
"@ -ErrorAction SilentlyContinue

    $fgTitle = [FgWindow]::GetTitle()
    # If the focused window is a terminal running Claude, skip the notification
    $terminalKeywords = @("claude", "terminal", "cmd", "powershell", "bash", "mintty", "windows terminal", "wt", "code")
    $isFocused = $false
    foreach ($kw in $terminalKeywords) {
        if ($fgTitle -imatch [regex]::Escape($kw)) {
            $isFocused = $true
            break
        }
    }
    if ($isFocused) { exit 0 }
}

# --- Read hook JSON from stdin ---
$hookInput = $null
$projectName = ""
$lastMsg = ""
if ([Console]::IsInputRedirected) {
    try {
        $raw = [Console]::In.ReadToEnd()
        if ($raw) {
            $hookInput = $raw | ConvertFrom-Json -ErrorAction SilentlyContinue
        }
    } catch {}
}

# Extract project name from cwd
if ($hookInput -and $hookInput.cwd) {
    $projectName = Split-Path $hookInput.cwd -Leaf
} elseif ($env:CLAUDE_PROJECT_DIR) {
    $projectName = Split-Path $env:CLAUDE_PROJECT_DIR -Leaf
}

# Extract last assistant message
if ($hookInput -and $hookInput.last_assistant_message) {
    $fullMsg = $hookInput.last_assistant_message
    [array]$lines = $fullMsg -split "`n" | Where-Object { $_.Trim().Length -gt 0 }
    if ($lines.Count -gt 0) {
        $lastMsg = ([string]$lines[-1]).Trim()
        if ($lastMsg.Length -gt 200) {
            $lastMsg = $lastMsg.Substring(0, 197) + "..."
        }
    }
}

# Fallback message
if (-not $lastMsg -and $Message) {
    $lastMsg = $Message
} elseif (-not $lastMsg) {
    $lastMsg = "Ready for input"
}

# Build title with workspace context
$title = "Claude Code"
if ($projectName -and $projectName.Length -gt 0) {
    $title = "Claude Code [$projectName]"
}

# Escape XML special characters
$lastMsg = $lastMsg.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;').Replace("'", '&apos;')
$title = $title.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;')

[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType = WindowsRuntime] | Out-Null

$toastXml = '<toast duration="short"><visual><binding template="ToastGeneric"><text>' + $title + '</text><text>' + $lastMsg + '</text></binding></visual><audio src="ms-winsoundevent:Notification.Default"/></toast>'

$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
$xml.LoadXml($toastXml)
$toast = [Windows.UI.Notifications.ToastNotification]::new($xml)
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier(
    '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
).Show($toast)
