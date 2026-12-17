#!/usr/bin/env bash
# Tests for plugins/wp-ops/hooks/context.sh. Run: bash tests/context-test.sh
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
hook="$here/plugins/wp-ops/hooks/context.sh"
home=$(mktemp -d)
mkdir -p "$home/.wp-ops" "$home/.wp-cli"
cat > "$home/.wp-ops/sites.json" <<'J'
{
  "sites": {
    "testbed": { "url": "https://arunstestbed.in", "route": "ssh" },
    "client-1": { "url": "https://example.com", "route": "ssh" }
  }
}
J
printf '@shop:\n  ssh: deploy@shop.example.com/var/www/html\n' > "$home/.wp-cli/config.yml"
pass=0; fail=0
expect() { # expect <add|none> <prompt text, JSON-escaped>
  local out code
  out=$(printf '{"session_id":"t","hook_event_name":"UserPromptSubmit","prompt":"%s"}' "$2" | HOME="$home" CLAUDE_PLUGIN_ROOT=/p bash "$hook" 2>/dev/null); code=$?
  if [ $code -ne 0 ]; then fail=$((fail+1)); echo "FAIL (exit $code): $2"; return; fi
  if { [ "$1" = add ] && printf '%s' "$out" | grep -q 'safety-rules.md'; } || { [ "$1" = none ] && [ -z "$out" ]; }; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL ($1): $2"; fi
}
# WordPress words and WP-CLI calls
expect add 'Before I change anything, export the database of my testbed site: run `wp @testbed db export` for me.'
expect add 'How is my WordPress site doing?'
expect add 'Quick one: run wp eval for me'
expect add 'The WP Ops guard keeps blocking things.'
expect add 'Here is the application password for the shop HTTP route'
expect add 'The link audit fails with manage_options'
expect add 'Clear the Elementor cache'
expect add 'make claude-ops an admin'
expect add 'WP-CLI says Error: This does not seem to be a WordPress installation.'
expect add 'Line one\nwp plugin list'
expect add 'wp'
# the user's own site labels (sites.json and the WP-CLI config)
expect add 'List all the users on testbed with their email addresses.'
expect add 'Is client-1 up?'
expect add 'check @shop please'
expect add 'Update Shop now'
# not WordPress
expect none 'Refactor my Python script to use pathlib.'
expect none 'Edit wpa_supplicant.conf for the office Wi-Fi'
expect none 'Read the testbedding notes'
expect none 'Explain the swp file vim left behind'
expect none 'sites are fine'
# switched off, and odd input
out=$(printf '{"prompt":"wp db export"}' | WP_OPS_CONTEXT=off HOME="$home" bash "$hook"); code=$?
if [ $code -eq 0 ] && [ -z "$out" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: WP_OPS_CONTEXT=off"; fi
out=$(printf 'not json at all' | HOME="$home" bash "$hook"); code=$?
if [ $code -eq 0 ] && [ -z "$out" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: not JSON"; fi
out=$(printf '' | HOME=/nonexistent bash "$hook"); code=$?
if [ $code -eq 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: empty input"; fi
rm -rf "$home"
echo "context tests: $pass passed, $fail failed"
[ $fail -eq 0 ]
