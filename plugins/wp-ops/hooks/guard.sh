#!/usr/bin/env bash
# WP Ops guard (PreToolUse hook for Claude Code).
#
# Refuses shell commands that run what safety rules 6 and 7 put outside
# WP Ops, by either route: a local `wp` (with or without an @alias) or a
# WP-CLI .phar run over SSH. It is a second line of defence behind the
# skills' own rules, built to catch mistakes, not a sandbox: a command built
# from variables or pipes into xargs can get past it.
#
# Input: the hook's JSON on standard input. Needs only bash, sed, tr and grep
# (Git Bash on Windows has them); no jq or Python. Keep this file ASCII with
# LF line endings (.gitattributes): with CRLF, bash cannot parse it.
# Exit 0 lets the command run; exit 2 refuses it and tells Claude why.
#
# The user can switch it off for a session by starting Claude Code with
# WP_OPS_GUARD=off in the environment. A command cannot switch it off.

if [ "${WP_OPS_GUARD:-on}" = "off" ]; then
  exit 0
fi

input=$(cat)

# Scan only the command, not the description or other fields. If the command
# cannot be picked out, scan everything (refusing too much is the safe side).
cmd=$(printf '%s' "$input" | tr '\r\n' ' ;' \
  | sed -n 's/.*"command"[[:space:]]*:[[:space:]]*"\(\([^"\\]\|\\.\)*\)".*/\1/p')
[ -n "$cmd" ] || cmd=$input

# Two readings of the command, both on one line, quotes removed (so that
# `wp "db" query` reads as `wp db query`): one with backslashes deleted, one
# with backslashes turned into slashes (so `C:\tools\wp-cli.phar` is seen).
# A newline separates commands, so it becomes `;` (a JSON \n, or a real one).
flat=$(printf '%s' "$cmd" | sed -e 's/\\n/; /g' -e 's/\\[rt]/ /g' | tr '\r\t' '  ' | tr '\n' ';' | sed -e "s/\\\\\"/\"/g" -e "s/[\"'\`]//g")
text1=$(printf '%s' "$flat" | sed -e 's/\\//g')
text2=$(printf '%s' "$flat" | sed -e 's/\\/\//g')

# A WP-CLI call: wp, wp-cli..., wp.bat/.cmd/.exe or wp....phar as a word
# (a path before it is fine), then anything in the same simple command.
W='(^|[^[:alnum:]_.-])(wp|wp-cli[[:alnum:]._-]*|wp\.(bat|cmd|exe)|wp[[:alnum:]._-]*\.phar)'
S='([[:space:]][^;|&]*)?[[:space:]]'
E='([[:space:];|&),}]|$)'

refuse() {
  printf 'WP Ops guard: refused `%s`. %s This is outside WP Ops (safety rules 6 and 7), so do not run it another way: tell the user it was not run and that they can run it themselves in their own terminal. If the match was only text (a commit message, a search pattern), say so and pass the text from a file instead (for example git commit -F).\n' "$1" "$2" >&2
  exit 2
}

match() {
  local t m
  for t in "$text1" "$text2"; do
    m=$(printf '%s' "$t" | grep -Eo "$1" | head -n 1 | sed -e 's/^[^[:alnum:]_.\/-]//' -e 's/^[[:space:]]*//')
    if [ -n "$m" ]; then printf '%s' "$m"; return; fi
  done
}

check() { # check <pattern> <reason>
  local m
  m=$(match "$1")
  [ -n "$m" ] && refuse "$m" "$2"
}

check "(^|[;[:space:]])[A-Za-z_][A-Za-z0-9_]*=([^;[:space:]]*/)?(wp|wp-cli[[:alnum:]._-]*|wp\.(bat|cmd|exe)|wp[[:alnum:]._-]*\.phar)([;[:space:]]|$)" "WP Ops runs WP-CLI only as a command written out in full: no variables holding it (routes.md section 3)."
check "${W}[[:space:]][^;|&]*[$]" "WP Ops runs WP-CLI only as a command written out in full: no variables, \$* or shell functions around it (routes.md section 3)."
check "${W}${S}db${E}" "WP Ops never runs wp db (queries, exports, imports, resets)."
check "${W}${S}(eval|eval-file|shell)${E}" "WP Ops never runs arbitrary PHP (wp eval, eval-file, shell)."
check "${W}[[:space:]][^;|&]*--(exec|require)([=[:space:]])" "WP Ops never runs arbitrary PHP (--exec, --require)."
check "${W}${S}search-replace${E}" "WP Ops never runs wp search-replace."
check "${W}${S}(plugin|theme)[[:space:]]+(delete|uninstall)${E}" "WP Ops never deletes or uninstalls plugins or themes."
check "${W}${S}core[[:space:]]+download[^;|&]*--force" "WP Ops never re-downloads WordPress over an existing install."
check "${W}${S}(plugin|theme|core)[[:space:]]+(install|update)[^;|&]*(https?:|\.zip)" "WP Ops never installs or updates from a URL or a zip file."
check "${W}${S}config[[:space:]]+(list|set|delete|create|edit|shuffle-salts|shuffle-keys|path)${E}" "WP Ops never lists or changes wp-config.php."
check "${W}${S}config[[:space:]]+get[[:space:]]+(DB_[A-Z_]*|[A-Z_]*(KEY|SALT|PASSWORD|SECRET|TOKEN)[A-Z_]*)${E}" "WP Ops never reads secrets from wp-config.php."
check "${W}${S}option[[:space:]]+(list|add|update|patch|delete)${E}" "WP Ops never lists options or changes them."
check "${W}${S}(package[[:space:]]+(install|update|uninstall)|cli[[:space:]]+update|super-admin|site[[:space:]]+(empty|delete))${E}" "WP Ops never installs WP-CLI packages, updates WP-CLI, changes super admins or empties sites."
check "(^|[^[:alnum:]_.-])(cat|less|more|head|tail|grep|egrep|sed|awk|strings|type|Get-Content|gc|Select-String)[[:space:]][^;|&]*wp-config\.php" "WP Ops never reads wp-config.php, which holds the database password and keys."
check "(^|[^[:alnum:]_.-])claude[[:space:]]+mcp[[:space:]]+get${E}" "WP Ops never runs claude mcp get, which can print an application password (use claude mcp list)."
check "(^|[^[:alnum:]_.-])(cat|less|more|head|tail|grep|egrep|sed|awk|jq|strings|type|Get-Content|gc|Select-String)[[:space:]][^;|&]*\.claude\.json" "WP Ops never reads Claude Code's configuration, which can hold application passwords."

# wp user: only list, get and help are reads.
for t in "$text1" "$text2"; do
  for m in $(printf '%s' "$t" | grep -Eo "${W}${S}user[[:space:]]+[[:alnum:]-]+" | sed -e 's/[[:space:]]\{1,\}/_/g'); do
    sub=${m##*_}
    case "$sub" in
      list|get|--help) ;;
      *) refuse "$(printf '%s' "$m" | sed -e 's/^[^[:alnum:]_.\/-]//' -e 's/_/ /g' -e 's/^ *//')" "WP Ops never changes WordPress users (only wp user list and wp user get are allowed)." ;;
    esac
  done
done

exit 0
