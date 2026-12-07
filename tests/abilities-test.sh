#!/usr/bin/env bash
# Tests for plugins/wp-ops/hooks/abilities.sh. Run: bash tests/abilities-test.sh
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
hook="$here/plugins/wp-ops/hooks/abilities.sh"
pass=0; fail=0
expect() { # expect <allow|block> <tool_input JSON>
  local code
  printf '{"tool_name":"mcp__wp-testbed__mcp-adapter-execute-ability","tool_input":%s}' "$2" | bash "$hook" 2>/dev/null; code=$?
  if { [ "$1" = allow ] && [ $code -eq 0 ]; } || { [ "$1" = block ] && [ $code -eq 2 ]; }; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL ($1, got exit $code): $2"; fi
}
expect allow '{"ability_name":"tessory/list-broken-links","parameters":{"status":["broken","error"],"per_page":100,"page":1}}'
expect allow '{"ability_name": "tessory/get-link-context", "parameters": {"link_id": 123, "max_places": 25}}'
expect block '{"ability_name":"core/update-option","parameters":{"name":"siteurl"}}'
expect block '{"ability_name":"tessory/fix-link","parameters":{}}'
expect block '{"ability_name":"tessory/list-broken-links-x","parameters":{}}'
expect block '{"parameters":{"ability_name_hint":"tessory/list-broken-links"}}'
expect block '{}'
expect block '{"ability_name":"core/update-option","parameters":{"ability_name":"tessory/list-broken-links"}}'
expect block '{"ability_name":"tessory/list-broken-links","parameters":{"ability_name":"core/update-option"}}'
echo "ability tests: $pass passed, $fail failed"
[ $fail -eq 0 ]
