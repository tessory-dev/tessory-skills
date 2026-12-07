#!/usr/bin/env bash
# WP Ops ability guard (PreToolUse hook for Claude Code).
#
# On a WP Ops site server (MCP server wp-<label>), lets the MCP Adapter's
# execute-ability tool run only the Tessory Link Monitor's two read-only
# abilities, which are all the link audit needs. Any other ability another
# plugin has made public is refused. Fails closed: if the ability's name
# cannot be read, the call is refused.
#
# Keep this file ASCII with LF line endings. Switched off, with guard.sh, only
# by WP_OPS_GUARD=off in Claude Code's environment.

if [ "${WP_OPS_GUARD:-on}" = "off" ]; then
  exit 0
fi

input=$(cat)
# Every "ability_name" in the input must be one of the two (a second one,
# nested in the parameters, could otherwise hide the real one).
names=$(printf '%s' "$input" | tr '\r\n' '  ' \
  | grep -o '"ability_name"[[:space:]]*:[[:space:]]*"[^"]*"' \
  | sed -e 's/.*:[[:space:]]*"\([^"]*\)"$/\1/')

if [ -z "$names" ]; then
  printf 'WP Ops ability guard: refused an execute-ability call whose ability_name could not be read. WP Ops runs only tessory/list-broken-links and tessory/get-link-context. Tell the user, quoting this message.\n' >&2
  exit 2
fi

for name in $names; do
  case "$name" in
    tessory/list-broken-links|tessory/get-link-context) ;;
    *)
      printf 'WP Ops ability guard: refused ability `%s`. WP Ops runs only tessory/list-broken-links and tessory/get-link-context through the MCP Adapter. Tell the user it was not run.\n' "$name" >&2
      exit 2 ;;
  esac
done
exit 0
