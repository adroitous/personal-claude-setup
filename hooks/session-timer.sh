#!/bin/bash
# Notify if an agent/task has been running for 10+ minutes
TIMEOUT_MINUTES=10
TIMEOUT_SECONDS=$((TIMEOUT_MINUTES * 60))

# Read hook JSON from stdin to get project and agent info
INPUT=$(cat)
PROJECT_NAME=$(echo "$INPUT" | sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | sed 's|.*/||')
AGENT_TYPE=$(echo "$INPUT" | sed -n 's/.*"agent_type"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')

(
  sleep "$TIMEOUT_SECONDS"
  MSG="Long-running task: ${AGENT_TYPE:-agents} running for ${TIMEOUT_MINUTES}min"
  if [ -n "$PROJECT_NAME" ]; then
    MSG="[$PROJECT_NAME] $MSG"
  fi
  powershell.exe -NoProfile -File "C:/Users/linvi/.claude/hooks/notify.ps1" -Message "$MSG" -Force
) &

exit 0
