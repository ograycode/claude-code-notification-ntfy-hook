#!/bin/bash

# Configuration
NTFY_SERVER="${NTFY_SERVER:-https://ntfy.sh}"

# Function to extract JSON field
extract_field() {
    local field="$1"
    local default="$2"
    
    if command -v jq >/dev/null 2>&1; then
        echo "$input" | jq -r ".$field // \"$default\""
    else
        echo "$input" | grep -o "\"$field\":\"[^\"]*\"" | cut -d'"' -f4 | head -n1
        [ -z "${PIPESTATUS[0]}" ] && echo "$default"
    fi
}

# Function to build notification message
build_message() {
    local hook_message="$1"
    local hook_event="$2"
    local cwd="$3"
    
    # Primary message
    if [ -n "$hook_message" ]; then
        message="$hook_message"
    else
        message="Hook event: ${hook_event:-notification}"
    fi
    
    # Add working directory if available
    if [ -n "$cwd" ]; then
        message="$message"$'\n'"📁 $(basename "$cwd")"
    fi
    
    echo "$message"
}

# Require NTFY_TOPIC to be set
if [ -z "$NTFY_TOPIC" ]; then
    echo "Error: NTFY_TOPIC environment variable must be set" >&2
    exit 1
fi

# Read JSON input from stdin
input=$(cat)

# Extract fields
session_id=$(extract_field "session_id" "unknown")
hook_event=$(extract_field "hook_event_name" "notification")
hook_message=$(extract_field "message" "")
cwd=$(extract_field "cwd" "")

# Build notification message
message=$(build_message "$hook_message" "$hook_event" "$cwd")

# Send notification to ntfy
response=$(curl -s -X POST \
  -H "Title: Claude Code" \
  -H "Tags: computer,claude" \
  -d "$message
Session: $session_id" \
  "$NTFY_SERVER/$NTFY_TOPIC" 2>&1)

if [ $? -eq 0 ]; then
    echo "Notification sent to $NTFY_SERVER/$NTFY_TOPIC"
else
    echo "Error: Failed to send notification" >&2
    exit 1
fi