#!/usr/bin/env bash
# WP Ops ability guard (PreToolUse hook for Claude Code).
#
# On a WP Ops site server (MCP server wp-<label>), allows only what the link
# audit needs: the MCP Adapter's discover-abilities and get-ability-info
# tools, its execute-ability tool for the Tessory Link Monitor's two
# read-only abilities, and those two abilities as tools of their own (a
# future dedicated Link Monitor server). Every other tool on a wp-* server is
# refused, such as the admin-only tools other plugins add (Hostinger AI
# Assistant brings dozens). Fails closed: if a name cannot be read, refuse.
#
# Keep this file ASCII with LF line endings. Switched off, with guard.sh, only
# by WP_OPS_GUARD=off in Claude Code's environment.

if [ "${WP_OPS_GUARD:-on}" = "off" ]; then
  exit 0
fi

input=$(cat)
flat=$(printf '%s' "$input" | tr '\r\n' '  ')

# The first "tool_name" is Claude Code's (tool_input comes after it); a key of
# the same name nested in the parameters must not be able to stand in for it.
tool=$(printf '%s' "$flat" | grep -o '"tool_name"[[:space:]]*:[[:space:]]*"[^"]*"' | head -n 1 \
  | sed -e 's/.*:[[:space:]]*"\([^"]*\)"$/\1/')
case "$tool" in
  mcp__wp-*__mcp-adapter-discover-abilities|mcp__wp-*__mcp-adapter-get-ability-info)
    exit 0 ;;
  mcp__wp-*__tessory[-_]list-broken-links|mcp__wp-*__tessory[-_]get-link-context)
    exit 0 ;;
  mcp__wp-*__mcp-adapter-execute-ability)
    ;; # checked below
  *)
    printf 'WP Ops ability guard: refused tool `%s`. On a WP Ops site server, WP Ops uses only the MCP Adapter discovery tools and the Link Monitor abilities tessory/list-broken-links and tessory/get-link-context. Tell the user it was not run.\n' "${tool:-unknown}" >&2
    exit 2 ;;
esac

# Every "ability_name" in the input must be one of the two (a second one,
# nested in the parameters, could otherwise hide the real one).
names=$(printf '%s' "$flat" \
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
