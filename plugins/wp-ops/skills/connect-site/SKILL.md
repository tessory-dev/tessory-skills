---
name: connect-site
description: Set-up guide for connecting Claude to a WordPress site for WP Ops — a WP-CLI alias for the health brief, updates and cache purge, and, for sites with the Tessory Link Monitor, an MCP Adapter connection for the link audit. Use when the user wants to connect a site, add another site, or when another WP Ops skill finds no usable connection.
---

# Connect a WordPress site

Follow `${CLAUDE_PLUGIN_ROOT}/references/safety-rules.md` throughout. This skill changes nothing on any site. It explains, checks, and, only if the user says yes, adds lines to the user's own configuration files on their computer.

WP Ops reaches a site in two ways:

| Route | Used by | Needs on the site | Credentials |
|---|---|---|---|
| **WP-CLI** (main route) | `site-health-brief`, `safe-update`, `cache-purge` | WP-CLI on the server, SSH access (or a local site) | The user's SSH key, in their own SSH set-up |
| **MCP Adapter** (links only) | `link-audit` | The MCP Adapter plugin and the Tessory Link Monitor | An application password, typed by the user into their own terminal |

Every site gets one short label, such as `shop` or `staging`. The WP-CLI alias is `@<label>` and the MCP server is `wp-<label>`, so every skill can name the site the same way.

## Step 1: ask what to connect

Ask, one question at a time:

1. A short label for the site, for example `shop`.
2. Its address, and whether it is **production** or **staging**.
3. Whether it is on this computer (Local, Studio, a container) or on a server reached by SSH.
4. Whether the Tessory Link Monitor is installed (only then is Step 3 needed).

Never ask for a password, an application password or a private key in the chat (safety rule 6).

## Step 2: the WP-CLI alias

1. Check that WP-CLI works on this computer: `wp --info`. If it is missing, point the user to <https://wp-cli.org/#installing> and stop here.
2. Show the user the alias to add to their global WP-CLI config, `~/.wp-cli/config.yml`, and explain each line:

   For a server reached by SSH:
   ```yaml
   @shop:
     ssh: deploy@shop.example.com:22/var/www/html
   ```
   For a site on this computer:
   ```yaml
   @shop:
     path: /Users/me/Local Sites/shop/app/public
   ```
   Replace the user, host, port and path with theirs. The SSH key itself stays in the user's SSH set-up (`~/.ssh/config` or their SSH agent).
3. Add the lines only if the user says yes. Otherwise let them paste them in.
4. Check the connection with these read-only commands, and show the results:
   ```
   wp @shop option get siteurl
   wp @shop core version
   ```
   If `siteurl` is not the address the user gave, stop: the alias points at the wrong site.
5. If the host has no WP-CLI or no SSH (some shared hosting), say plainly that the health brief, updates and cache purge cannot run on that site, and offer Step 3 only for the link audit.

## Step 3: the MCP Adapter (only for sites with the Link Monitor)

1. On the site, the user installs and activates the **MCP Adapter** plugin (WordPress.org slug `mcp-adapter`), from Plugins → Add New or with `wp @shop plugin install mcp-adapter --activate` **after** they confirm. Installing a plugin is a change to the site, so it is the user's decision, not this skill's.
2. Recommend a dedicated WordPress user for Claude (for example `claude-ops`), so access can be revoked without touching the owner's own account. Give it the **Editor** role: the Link Monitor's abilities need only the capability to see its Links screen (`edit_others_posts`, Editors and Administrators, by default), so an administrator account is not needed.
3. The user creates an **application password** for that user in the admin: Users → Profile → Application Passwords → name it "WP Ops" → Add. WordPress shows it once.
4. The user adds the MCP server **in their own terminal**, not in this chat, replacing the address and user name:
   ```
   claude mcp add wp-shop --scope user \
     -e WP_API_URL=https://shop.example.com/wp-json/mcp/mcp-adapter-default-server \
     -e WP_API_USERNAME=claude-ops \
     -e WP_API_PASSWORD='paste the application password here' \
     -e OAUTH_ENABLED=false \
     -- npx -y @automattic/mcp-wordpress-remote
   ```
   This needs Node.js on the computer. For a site on this computer, WP-CLI's own transport needs no application password:
   ```
   claude mcp add wp-shop --scope user -- wp @shop mcp-adapter serve --server=mcp-adapter-default-server --user=claude-ops
   ```
5. After Claude Code restarts, check that the server answers: call the `mcp-adapter-discover-abilities` tool of `wp-shop`, and confirm the list includes `tessory/list-broken-links` and `tessory/get-link-context`. Core WordPress abilities stay hidden unless the site owner has made them public, which WP Ops does not need.

## Step 4: confirm and summarise

Tell the user, for this site: the label, production or staging, which routes work, and which WP Ops skills can now run. Suggest `site-health-brief` as the first thing to try.

## Removing a site

Delete the `@<label>` block from `~/.wp-cli/config.yml`, run `claude mcp remove wp-<label>`, and revoke the "WP Ops" application password in the site's admin.
