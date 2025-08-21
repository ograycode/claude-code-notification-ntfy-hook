# Claude Code ntfy Notifications

Dead simple notification hook for Claude Code that sends notifications to ntfy.

## Setup

1. Make the script executable:
   ```bash
   chmod +x claude-ntfy-hook.sh
   ```

2. Copy the hook configuration to your Claude Code settings file (`~/.claude/settings.json`):
   ```json
    {
      "hooks": {
        "Notification": [
          {
            "hooks": [
              {
                "type": "command",
                "command": "/path/to/claude-ntfy-hook.sh"
              }
            ]
          }
        ]
      },
      "env": {
        "NTFY_TOPIC": "<your topic>",
        "NTFY_SERVER": "https://ntfy.sh"
      }
    }
   ```

3. Subscribe to your ntfy topic on your phone or computer

## Configuration

- `NTFY_TOPIC`: Your ntfy topic name (**required**)
- `NTFY_SERVER`: ntfy server URL (default: `https://ntfy.sh`)

## What gets notified

Claude Code sends notifications for:
- Tool permission requests
- Input idle notifications (60+ seconds)

## Requirements

- `curl`
- `jq`
- Internet connection