# personal-claude-setup

Windows 11 notification hooks for Claude Code. Get toast notifications in the Windows notification center when Claude needs your attention.

## What it does

| Hook | Trigger | Behavior |
|------|---------|----------|
| **Stop** | Claude finishes responding | Toast with project name + last line of response. **Only if terminal is not focused.** |
| **SubagentStop** | Background agent completes | Always notifies (you're likely away during long agent work) |
| **SubagentStart** | Agent spawns | Starts 10-min timer. If still running, force-notifies with agent type |

## Install

```powershell
powershell -File install.ps1
```

Then restart Claude Code.

## Files

```
hooks/
  notify.ps1         # Windows 11 toast notification script
  session-timer.sh   # Background timer for long-running agents
settings.json        # Claude Code hook configuration
install.ps1          # Installer script
```

## How it works

- `notify.ps1` reads Claude Code's hook JSON from stdin to extract the project name (`cwd`) and last assistant message
- Before showing a toast, it checks if the foreground window is a terminal/editor — if so, it skips the notification (you're already looking)
- Uses Windows 11 native toast API via PowerShell's registered AppUserModelId so notifications appear in the right-side notification center
- `session-timer.sh` spawns a background sleep process that fires after 10 minutes with `-Force` (always shows, even if terminal is focused)

## Customization

- Change timeout: edit `TIMEOUT_MINUTES=10` in `hooks/session-timer.sh`
- Change terminal detection keywords: edit `$terminalKeywords` array in `hooks/notify.ps1`
- Force notifications always: use `-Force` flag on notify.ps1
