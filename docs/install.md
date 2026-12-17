# Install guide: WP Ops

This guide takes you from nothing to your first health brief, then to the link audit and updates. It assumes Windows, because that is the hardest case; on macOS and Linux the same commands work in Terminal, and the SSH steps are shorter.

Allow about 20 minutes the first time, most of it for SSH.

**Start with a staging site, not production.** WP Ops is read-only until you ask for a change, but your first run should still be somewhere a mistake costs nothing.

## Contents

1. [Before you start](#1-before-you-start)
2. [Install the plugin](#2-install-the-plugin)
3. [Set up SSH to your server](#3-set-up-ssh-to-your-server)
4. [Find your site's PHP version](#4-find-your-sites-php-version)
5. [Connect the site](#5-connect-the-site)
6. [Your first health brief](#6-your-first-health-brief)
7. [Updates and the cache purge](#7-updates-and-the-cache-purge)
8. [The link audit (sites with the Tessory Link Monitor)](#8-the-link-audit-sites-with-the-tessory-link-monitor)
9. [Keeping WP Ops up to date, and removing it](#9-keeping-wp-ops-up-to-date-and-removing-it)
10. [Troubleshooting](#10-troubleshooting)

## 1. Before you start

You need:

- **Claude Code**, signed in. Check in a terminal: `claude --version` prints a version number (2.1.337 or later).
- **A WordPress site whose server you can reach by SSH**, with WP-CLI on the server. Many managed hosts include both (Hostinger does, on plans with SSH access). If your host has no SSH, only the link audit can work (section 8).
- **A backup plugin**, ideally UpdraftPlus, before you use the update routine. WP Ops reads UpdraftPlus's own record of the last backup; with another plugin it asks you instead.
- On Windows: **Git for Windows** (it gives Claude Code the Git Bash shell WP Ops uses). Check: `git --version` prints a version number.

You do **not** need WP-CLI on your own computer. WP Ops runs the server's own WP-CLI over SSH.

## 2. Install the plugin

Open a terminal (on Windows, PowerShell: press the Windows key, type `powershell`, press Enter). Run these two commands, one at a time:

```
claude plugin marketplace add tessory-dev/tessory-skills
```

```
claude plugin install wp-ops@tessory-skills
```

The second one should end with a line saying `wp-ops` was installed. If Claude Code was already open, close it (`/exit`) and start it again, so it loads the plugin.

To check: start Claude Code (`claude`) and type `/wp-ops`. You should see the five commands: `connect-site`, `site-health-brief`, `link-audit`, `safe-update` and `cache-purge`.

## 3. Set up SSH to your server

WP Ops connects the way you would: with your SSH key, through your own SSH settings. It never sees the key.

Skip this section if `ssh <your-host> true` already works for you without asking for a password.

The example below uses Hostinger. Other hosts have the same three things (an address, a port and a user name) under a similar name in their control panel.

### 3.1 Turn on SSH and note the details

1. In **hPanel**, open your website, then **Advanced → SSH Access**.
2. If SSH is off, turn it on.
3. Note the **IP address**, the **port** (Hostinger uses `65002`) and the **username** (it looks like `u123456789`).

### 3.2 Make a key on your computer

In PowerShell, run (change `shop` to a short name for your site):

```
ssh-keygen -t ed25519 -f "$HOME\.ssh\shop_ed25519" -C "wp-ops"
```

It asks for a passphrase. Press Enter twice for none, or set one and use the SSH agent (3.5). Two files appear in `C:\Users\<you>\.ssh\`: `shop_ed25519` (private: never share it) and `shop_ed25519.pub` (public).

Show the public key, so you can copy it:

```
Get-Content "$HOME\.ssh\shop_ed25519.pub"
```

### 3.3 Add the public key to the server

In hPanel, on the same **SSH Access** page, find the SSH keys section and choose to add a key. Give it a name (for example "WP Ops desktop"), paste the whole line from 3.2 (it starts with `ssh-ed25519`), and save.

### 3.4 Give the server a short name

Open (or create) your SSH config file in Notepad:

```
notepad "$HOME\.ssh\config"
```

If Notepad asks to create the file, say yes. Add these lines, with your own values from 3.1, and save. In Notepad's **Save as type**, choose **All files**, so it does not add `.txt`:

```
Host shop
  HostName 123.45.67.89
  Port 65002
  User u123456789
  IdentityFile ~/.ssh/shop_ed25519
```

### 3.5 Test it

```
ssh shop true
```

The first time, SSH asks whether to trust the server's fingerprint: type `yes`. After that, the command should return with no output and no password prompt. That is what WP Ops needs.

If you set a passphrase in 3.2, load the key into the Windows SSH agent once (in PowerShell **run as administrator** for the first two lines):

```
Get-Service ssh-agent | Set-Service -StartupType Automatic
```

```
Start-Service ssh-agent
```

```
ssh-add "$HOME\.ssh\shop_ed25519"
```

## 4. Find your site's PHP version

Hosts often run WP-CLI with a different PHP from the site. If a plugin needs the newer one, WordPress will not even load. WP Ops avoids this by running WP-CLI with the site's own PHP, so it asks you which version the site runs on.

On Hostinger: **hPanel → Advanced → PHP Configuration**. Note the version, for example `8.3`.

## 5. Connect the site

Start Claude Code in a working folder of your own, for example:

```
mkdir "$HOME\wp-ops-work"; cd "$HOME\wp-ops-work"; claude
```

Then type:

```
/wp-ops:connect-site
```

Claude first checks that WP Ops' guard is active, then asks, one at a time:

1. **A short label** for the site, such as `shop` (lowercase letters, digits and `-`).
2. **Its address**, and whether it is **production** or **staging**.
3. **Where it runs:** on a server reached by SSH (answer with the host name from 3.4, such as `shop`), or on your computer.
4. **Whether the Tessory Link Monitor is installed.**
5. **The WordPress folder on the server.** On Hostinger it is usually `~/domains/<your-domain>/public_html`.
6. **The site's PHP version** (from section 4).

Unless you have told it otherwise, Claude Code asks your permission before each command it runs. Each check is read-only: SSH works; `wp-config.php` is in that folder; WP-CLI is on the server; the PHP binary for your version exists; WordPress loads with it and its address matches the one you gave.

At the end, Claude shows the entry it would add to `~/.wp-ops/sites.json` on your computer and explains each field. It holds no secrets. Say yes to save it.

Never paste a password, an application password or a private key into the chat. WP Ops never needs one there.

## 6. Your first health brief

Ask in plain words:

```
how is the shop site doing?
```

or type `/wp-ops:site-health-brief shop`. Claude runs the preflight (guard, PHP, site address), then about twelve read-only WP-CLI commands, and reports in three groups: **Critical**, **Needs attention** and **Fine**. The counts in the headline are counted from the rows in the report.

A checksum "failure" is not always a hack: extra files that another plugin added (such as shape dividers inside Elementor's folder) show up there too. The brief says which files and whether any were modified.

## 7. Updates and the cache purge

These two change your site, so they run **only when you type the command**.

### Updates

```
/wp-ops:safe-update shop
```

1. **Backup check.** With UpdraftPlus active, WP Ops reads its last backup: it must be under 24 hours old, include the database and have finished without errors. Otherwise it asks you. No fresh backup, no update: take one (UpdraftPlus → Backup Now) and run the command again.
2. **A baseline** of the home page and `/wp-admin/`, so later checks compare like with like.
3. **The list** of pending updates. You pick what to update.
4. **One item at a time**, each with its own yes. Before a plugin update its files are checked against WordPress.org's checksums, and the old version is noted.
5. **A health check after each one.** If something breaks, Claude stops and gives you the rollback steps: deactivate, reinstall the old version, or restore the backup, each only with your yes.

Production only when you name it. A WordPress major release or a database upgrade only when you ask, each with its own yes.

### Cache purge

```
/wp-ops:cache-purge shop
```

Claude finds which caches the site has (Elementor, WP Rocket, LiteSpeed, an object cache), proposes one plan in the right order, and runs it after your yes. It changes no settings and installs nothing. WP Rocket's commands need the WP Rocket CLI package on the server; without it, clear WP Rocket from the admin bar. A CDN or host cache it cannot reach is named, so you can clear it yourself.

## 8. The link audit (sites with the Tessory Link Monitor)

The link audit reads the [Tessory Link Monitor](https://tessory.app/link-monitor/)'s findings through the official MCP Adapter. It never crawls your site itself.

1. **On the site:** install and activate the **MCP Adapter** plugin (Plugins → Add New → search "MCP Adapter"). Installing plugins is your decision; WP Ops never installs anything.
2. **A WordPress user for Claude:** Users → Add New, user name `claude-ops`, role **Editor**. That is enough for the Link Monitor's two read-only abilities. Never make it an administrator.
3. **Add the site's MCP server to Claude Code.** Run `/wp-ops:connect-site shop` again and say the Link Monitor is installed: Claude checks the adapter and gives you the exact `claude mcp add` command, built from your `sites.json` entry. Over SSH it needs no password and no Node.js. Run it in your own terminal (or in Claude Code with a leading `!`).
4. **Restart Claude Code** (`/exit`, then `claude --continue`). Claude checks that the server answers with the Link Monitor's two abilities and offers to record the site as `ready`.
5. Ask "any broken links on shop?" or type `/wp-ops:link-audit shop`.

**If every call is refused with "User lacks required capability: manage_options",** a hosting plugin (seen with Hostinger AI Assistant) has replaced the MCP Adapter's default server with admin-only tools. The link audit cannot run on that site yet; a dedicated Link Monitor MCP server is planned to fix it. Do not make `claude-ops` an administrator to get round it: on such a site that would hand Claude all of that plugin's admin tools. WP Ops offers to record the site as `blocked`, and the health brief stops offering the audit.

## 9. Keeping WP Ops up to date, and removing it

**Update** (then restart Claude Code):

```
claude plugin marketplace update tessory-skills
```

```
claude plugin update wp-ops@tessory-skills
```

**Remove a site:** delete its entry from `~/.wp-ops/sites.json` (in Notepad: `notepad "$HOME\.wp-ops\sites.json"`), remove its MCP server with `claude mcp remove wp-shop`, and in the site's admin delete the `claude-ops` user or its application password.

**Remove WP Ops:**

```
claude plugin uninstall wp-ops@tessory-skills
```

```
claude plugin marketplace remove tessory-skills
```

Your `~/.wp-ops/sites.json` and SSH settings stay where they are; delete them yourself if you no longer need them.

## 10. Troubleshooting

| What you see | What it means | What to do |
|---|---|---|
| "Guard is active" | The preflight's test command was refused by the guard, as it should be | Nothing: this is the good result |
| The guard check is **not** refused | The guard hook is not running (in Cowork, or with `WP_OPS_GUARD=off`) | In Claude Code, start a new session without `WP_OPS_GUARD=off`. The two skills that change a site ask for your word before going on without it |
| `Permission denied (publickey)` | The server did not accept your key | Check 3.3 (the public key is added) and 3.4 (`IdentityFile` points to the private key). With a passphrase, run `ssh-add` (3.5) |
| `ssh shop true` works in PowerShell, but Claude's SSH fails | Git Bash's `ssh` cannot see the Windows SSH agent | Tell Claude during `connect-site`; it can use the Windows SSH program instead (`C:/Windows/System32/OpenSSH/ssh.exe`) and records it in `sites.json` |
| A PHP fatal error while connecting | WP-CLI ran with the wrong PHP, or a plugin is broken | Check the version in section 4 and tell Claude; it picks the matching PHP binary |
| "PHP mismatch" in the preflight | The recorded PHP version no longer matches the binary (you changed the site's PHP in the panel, for example) | Run `/wp-ops:connect-site shop` again |
| Page checks report 403, but the site works in your browser | Bot protection is refusing `curl` | WP Ops compares against its baseline; look at the site in a browser when it asks |
| "User lacks required capability: manage_options" | A hosting plugin has taken over the MCP Adapter | See the end of section 8 |
| A command you give in PowerShell runs against the wrong site, or says no site | PowerShell drops a bare `@shop` | Quote it: `wp '@shop' plugin list`. WP Ops' own commands always run through Git Bash |
| Claude declines to run a command, such as `wp db export` | It is on the never-run list | Run it yourself in your own terminal if you need it. WP Ops will not run it, and switching the guard off does not change that |

Still stuck? Write to hello@tessory.app with what you ran and what you saw. Leave out passwords and keys.
