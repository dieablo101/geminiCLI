#!/bin/bash

# --- CONFIG ---
API_KEY="$GEMINI_API_KEY"
# Try 'gemini-pro' if 'gemini-1.5-flash' continues to fail
MODEL="gemini-3.1-flash-lite-preview"
API_URL="https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${API_KEY}"


# --- DNS FIX ---
if ! nslookup google.com > /dev/null 2>&1; then
    echo "nameserver 8.8.8.8" > /etc/resolv.conf
fi

# --- INPUT ---
USER_INPUT="${*:-test}"

# --- JSON CONSTRUCTION ---
# This matches the EXACT schema required for v1beta system instructions
JSON_PAYLOAD=$(jq -n \
  --arg sys "Your name is Gemini. You are Kyles teacher. respond in only code snippits and only talk about code. The following languages apply, C++, C#, Javascript, Golang, Python, Rust, Bash" \
  --arg prompt "$USER_INPUT" \
  '{
    "system_instruction": { "parts": [ { "text": $sys } ] },
    "contents": [ { "parts": [ { "text": $prompt } ] } ]
  }')

# --- THE CALL ---
RESPONSE=$(curl -s -X POST "$API_URL" \
    -H 'Content-Type: application/json' \
    -d "$JSON_PAYLOAD")

# --- OUTPUT ---
echo -e "\n\033[1;34m[Gemini]\033[0m:"
echo "$RESPONSE" | jq -r '.candidates[0].content.parts[0].text // .error.message'
echo ""
