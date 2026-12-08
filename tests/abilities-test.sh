#!/usr/bin/env bash
# Tests for plugins/wp-ops/hooks/abilities.sh. Run: bash tests/abilities-test.sh
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
hook="$here/plugins/wp-ops/hooks/abilities.sh"
pass=0; fail=0
EXE='mcp__wp-testbed__mcp-adapter-execute-ability'
expect() { # expect <allow|block> <tool_name> <tool_input JSON>
  local code
  printf '{"session_id":"t","hook_event_name":"PreToolUse","tool_name":"%s","tool_input":%s}' "$2" "$3" | bash "$hook" 2>/dev/null; code=$?
  if { [ "$1" = allow ] && [ $code -eq 0 ]; } || { [ "$1" = block ] && [ $code -eq 2 ]; }; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL ($1, got exit $code): $2 $3"; fi
}
# execute-ability: only the two Link Monitor abilities
expect allow "$EXE" '{"ability_name":"tessory/list-broken-links","parameters":{"status":["broken","error"],"per_page":100,"page":1}}'
expect allow "$EXE" '{"ability_name": "tessory/get-link-context", "parameters": {"link_id": 123, "max_places": 25}}'
expect block "$EXE" '{"ability_name":"core/update-option","parameters":{"name":"siteurl"}}'
expect block "$EXE" '{"ability_name":"tessory/fix-link","parameters":{}}'
expect block "$EXE" '{"ability_name":"tessory/list-broken-links-x","parameters":{}}'
expect block "$EXE" '{"parameters":{"ability_name_hint":"tessory/list-broken-links"}}'
expect block "$EXE" '{}'
expect block "$EXE" '{"ability_name":"core/update-option","parameters":{"ability_name":"tessory/list-broken-links"}}'
expect block "$EXE" '{"ability_name":"tessory/list-broken-links","parameters":{"ability_name":"core/update-option"}}'
# discovery tools and the abilities as their own tools
expect allow 'mcp__wp-testbed__mcp-adapter-discover-abilities' '{}'
expect allow 'mcp__wp-shop__mcp-adapter-get-ability-info' '{"ability_name":"tessory/list-broken-links"}'
expect allow 'mcp__wp-testbed__tessory-list-broken-links' '{"status":["broken"]}'
expect allow 'mcp__wp-testbed__tessory_get-link-context' '{"link_id":5}'
# every other tool on a wp-* server (other plugins' own tools)
expect block 'mcp__wp-testbed__hostinger-ai-assistant-rest-endpoint' '{"method":"DELETE","path":"/wp/v2/posts/1"}'
expect block 'mcp__wp-testbed__woo-products-bulk-delete' '{}'
expect block 'mcp__wp-testbed__elementor-update-container' '{}'
expect block 'mcp__wp-testbed__hostinger-rest-endpoint' '{"tool_name":"mcp__wp-testbed__mcp-adapter-discover-abilities"}'
expect block '' '{}'
echo "ability tests: $pass passed, $fail failed"
[ $fail -eq 0 ]
