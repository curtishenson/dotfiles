#!/bin/sh
# Ask before any outbound tool call whose input contains the user's email.
grep -qiE 'curtis(@|%40)kraftwerkdesign\.com' || exit 0
cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"Tool input contains your email address. Approve only if you want it sent."}}
EOF
