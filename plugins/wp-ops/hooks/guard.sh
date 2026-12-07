#!/usr/bin/env bash
# WP Ops guard (PreToolUse hook for Claude Code).
#
# Refuses shell commands that run the WP-CLI commands safety rule 7 puts
# outside WP Ops, by either route: a local `wp` (with or without an @alias)
# or a WP-CLI .phar run over SSH. It is a second line of defence behind the
# skills' own rules, built to catch mistakes, not a sandbox.
#
# Input: the hook's JSON on standard input. It needs only bash, sed, tr and
# grep (Git Bash on Windows has them); no jq or Python.
# Exit 0 lets the command run; exit 2 refuses it and tells Claude why.
#
# The user can switch it off for a session by starting Claude Code with
# WP_OPS_GUARD=off in the environment. A command cannot switch it off.

if [ "${WP_OPS_GUARD:-on}" = "off" ]; then
  exit 0
fi

input=$(cat)

# One line; JSON escapes and quotes removed, so `wp "db" query` and
# `wp 'db' query` read like `wp db query`. Erring towards refusing is fine.
text=$(printf '%s' "$input" \
  | sed -e 's/\\[nrt]/ /g' \
  | tr '\r\n\t' '   ' \
  | sed -e 's/\\//g' -e "s/[\"'\`]//g")

# A WP-CLI call: `wp` or `wp-cli….phar` as a word (paths allowed before it),
# then any @alias and --global-flags, then the command.
W='(^|[^[:alnum:]_.-])(wp|wp-cli[[:alnum:]._-]*\.phar)'
G='([[:space:]]+(@[^[:space:];|&]+|--?[[:alnum:]][[:alnum:]_-]*(=[^[:space:];|&]*)?))*'
P="${W}${G}[[:space:]]+"
E='([[:space:];|&),}]|$)'

refuse() {
  printf 'WP Ops guard: refused `%s`. %s This is outside WP Ops (safety rule 7). Do not try another way; tell the user it was not run and that they can run it themselves.\n' "$1" "$2" >&2
  exit 2
}

match() {
  printf '%s' "$text" | grep -Eo "$1" | head -n 1 | sed -e 's/^[^[:alnum:]_.-]//' -e 's/^[[:space:]]*//'
}

m=$(match "${P}db${E}")
[ -n "$m" ] && refuse "$m" "WP Ops never runs wp db (queries, exports, imports, resets)."

m=$(match "${P}(eval|eval-file|shell)${E}")
[ -n "$m" ] && refuse "$m" "WP Ops never runs arbitrary PHP (wp eval, eval-file, shell)."

m=$(match "${P}search-replace${E}")
[ -n "$m" ] && refuse "$m" "WP Ops never runs wp search-replace."

m=$(match "${P}(plugin|theme)[[:space:]]+(delete|uninstall)${E}")
[ -n "$m" ] && refuse "$m" "WP Ops never deletes or uninstalls plugins or themes."

m=$(match "${P}core[[:space:]]+download[^;|&]*--force")
[ -n "$m" ] && refuse "$m" "WP Ops never re-downloads WordPress over an existing install."

# wp user: only `list` and `get` are reads.
for m in $(printf '%s' "$text" | grep -Eo "${P}user[[:space:]]+[[:alnum:]-]+" | sed -e 's/[[:space:]]\{1,\}/_/g'); do
  sub=${m##*_}
  case "$sub" in
    list|get) ;;
    *) refuse "$(printf '%s' "$m" | sed -e 's/^[^[:alnum:]_.-]//' -e 's/_/ /g' -e 's/^ *//')" "WP Ops never changes WordPress users (only wp user list and wp user get are allowed)." ;;
  esac
done

exit 0
