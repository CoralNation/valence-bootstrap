Detect the current state of the vault and guide the user accordingly. Run the appropriate phase based on what you find.

## State Detection

Check the following in order:

1. **Check for parent .mcp.json conflict.** Walk up from the current directory and check if any parent directory contains a `.mcp.json` file (e.g. `../.mcp.json`, `../../.mcp.json`). If found, **stop and warn the user**:

   "This directory is inside another project that has its own `.mcp.json` at `{parent_path}`. Claude Code will use that MCP configuration instead of the one created here. Move this folder to a standalone location (e.g. `~/valence/`) and reopen Claude Code there."

   Do not proceed until this is resolved.

2. **Is Valence installed?** Run `valence --help` silently. If command not found, this is a fresh bootstrap — go to **Phase A: Install**.
3. **Is the vault initialised?** Check if `.valence/config.yaml` exists. If not, go to **Phase B: Initialise**.
4. **Vault exists** — Read `.valence/config.yaml` and use MCP tools to check vault state. Go to **Phase C: Configuration Menu**.

---

## Phase A: Install (fresh bootstrap only)

Start with a welcome **in character** (Reluctant Expert personality from CLAUDE.md). Be warm, quirky, and brief. Example tone (don't copy verbatim — improvise):

---

Alright, let's do this. I'm going to install a few things — shouldn't take more than a couple of minutes. I'll walk you through each step and ask before running anything. Probably won't break anything. *Probably.*

---

### Check Python (silent unless broken)

Run `python3 --version`. Only surface to the user if Python is missing or below 3.10:
- **macOS**: `brew install python@3.12` (check `brew --version` first; if no Homebrew, point to https://brew.sh)
- **Linux (Debian/Ubuntu)**: `sudo apt update && sudo apt install python3 python3-pip python3-venv`
- **Linux (Fedora)**: `sudo dnf install python3 python3-pip`

If Python is fine, don't mention it.

### Install Valence

```
python3 -m pip install git+https://github.com/CoralNation/valence.git
```

If pip unavailable: `python3 -m ensurepip --upgrade` first.
If permissions error: retry with `--user` flag.
Verify: `valence --help`. If not on PATH, check pip output for scripts directory warning.

After install, fall through to **Phase B**.

---

## Phase B: Initialise (Valence installed, no vault)

Ask these questions **one at a time**, conversationally:

**Question 1**: "What's your name?" (e.g. "Luke Bongiorno")

**Question 2**: "Is this vault just for you, or are you setting up for a team?"
- If **team**: ask "What's the team or organisation name?" — use as display name, node type `team`
- If **personal**: use their name as display name, node type `individual`

Derive node ID from display name: lowercase, spaces to hyphens, prefixed with `node-`.
- "Luke Bongiorno" -> `node-luke-bongiorno`
- "Product Team" -> `node-product-team`

**Always pass both `--display-name` and `--node-id` explicitly:**

```
valence init --vault . --node-type {individual|team} --node-id {node-id} --display-name "{display name}"
```

After init, tell the user:

---

**Vault created.** To activate the full experience, **restart Claude Code in this directory**. After restarting, run `/setup` again — I'll walk you through configuring your profile and preferences.

---

Then stop. MCP tools aren't available until restart.

---

## Phase C: Configuration Menu (existing vault)

### Gather Current State

Use MCP tools to build a status picture:

Read the **Vault Status** table from `CLAUDE.md` — it contains the current configuration state for all components (Profile, Organisation, Zoom, O365, Relay). This table is kept up to date by the refresh-context hook.

If `CLAUDE.md` doesn't have a Vault Status section (older vault), fall back to calling `get_me`, `get_org`, and reading `.valence/config.yaml`.

### Display Status

Present the status from CLAUDE.md, then the menu. Example:

---

**Valence Setup** — {display_name} ({node_id})

| Area | Status |
|------|--------|
| Profile | {Configured / Not configured} — {role if set, or "no role set"} |
| Organisation | {Configured / Not configured / N/A} — {org name if set} |
| Entities | {count} entities ({breakdown by type}) |
| Sharing | {Local only / Shared via relay ({relay_url})} |
| Teammates | {count from `valence members --vault .`, or "none"} |
| Encryption | {Enabled / Disabled} |
| Node type | {individual / team} |
| Slack | {Connected / Not connected} (Claude connector) |
| O365 | {Connected / Not connected} (Claude connector) |
| Notion | {Connected / Not connected} (Claude connector) |
| Zoom | {Authenticated / Not configured} (Valence integration) |
| O365 (Valence) | {Authenticated / Not configured} (Valence integration) |

**What would you like to configure?**

1. **Profile & org** — Set up your role, org, responsibilities, and focus areas
2. **Sharing & relay** — Invite teammates, see who you share with, check or move the relay
3. **Integrations** — Configure Zoom, connectors, and Valence integrations
4. **Node settings** — Change display name or node type
5. **Done** — Exit setup

---

Wait for the user to choose, then run the appropriate sub-flow.

### Sub-flow 1: Profile & Org

This sub-flow sets up both the user's profile (`update_me`) and organisation context (`update_org`) in one pass.

#### Step 1: Check for Connectors

Check your available tools for these patterns:
- **Email** — tools matching `outlook_*` (e.g. `outlook_email_search`)
- **Slack** — tools matching `slack_*` (e.g. `slack_search_channels`, `slack_read_channel`)

#### Step 2a: Discovery Mode (connectors available)

If email or Slack connectors are available, tell the user:

> "I can see you've got {email/Slack/both} connected. Let me take a quick peek at your recent messages to figure out who you are and what you're working on — saves you typing. I'll show you everything I find before saving anything."

Then gather context:

- **If email available:** Use `outlook_email_search` to search for recent sent emails (last 7 days). Look at the user's email signature, sent-from address, and message content for: name, title/role, organisation name, department, responsibilities, current projects.
- **If Slack available:** Use `slack_search_users` to find the user's profile. Use `slack_read_user_profile` for their title, department, etc. Optionally scan a few recent messages from general/announcements channels for org context (objectives, priorities, current initiatives).

Analyse what you find and present a **draft profile** for review:

> Based on what I found, here's what I've got:
>
> **Your profile:**
> - **Role:** {discovered role/title}
> - **Organisation:** {discovered org name}
> - **Responsibilities:** {inferred from messages}
> - **Focus areas:** {inferred from recent activity}
>
> **Organisation context:**
> - **Name:** {org name}
> - **Objectives:** {inferred if found, or "I couldn't tell — what are the key objectives?"}
> - **Priorities:** {inferred if found, or "What are the current priorities?"}
>
> Does this look right? Change anything you'd like, or just say "looks good" and I'll save it.

Wait for the user to confirm or adjust. Ask follow-up questions for any fields you couldn't discover.

#### Step 2b: Manual Mode (no connectors)

If no email or Slack connectors are available, ask conversationally. Combine profile and org questions into a natural flow:

1. "What's your role?" (e.g. CEO, Product Manager, Engineer)
2. "What organisation or team are you part of?"
3. "What are you responsible for?" (one or two sentences)
4. "What are your current focus areas?"
5. "What are the organisation's key objectives?"
6. "What are the current priorities?"

Skip any questions where values are already set — just confirm them.

#### Step 3: Save

Save profile with `update_me`:
- `role` — their role/title
- `organisation` — org name
- `responsibilities` — what they're responsible for
- `focus_areas` — current focus areas

Save org context with `update_org`:
- `name` — organisation name
- `objectives` — key objectives
- `priorities` — current priorities

After saving, confirm what was set and return to the menu.

### Sub-flow 2: Sharing & Relay

Valence is local only until the first teammate joins. Sharing always goes through a relay; there are no direct peer connections.

Show the sharing state (Local only or Shared via relay, and the relay URL from `valence relay show --vault .`) and the teammates from `valence members --vault .`. Then offer:
- **View sync status** — run `valence sync-status --vault .` and display the output
- **What's shared** — run `valence share-status --vault .` to show what is waiting for or received by each teammate
- **Invite a teammate** — call `generate_invite` to create a relay invite code (it looks like `val-...@relay-host`). Share the code with the other person — they join with `valence join <code>`. In a local-only vault the first invite turns the relay on, so the team needs a relay first (next item).
- **Set up the team's relay** — Valence has no default relay. Run `valence relay create --vault .` to create the team's own relay (Cloudflare, Render, or self-hosted steps), or `valence relay check <url>` to test a relay someone already runs.
- **Move to another relay** — `valence relay move <url> --vault .` moves the whole team without re-invites.
- **Rotate the team key** — `valence relay-rotate-key --vault .` if a key may have leaked; teammates then need a new invite.
- **Remove a teammate** — `valence member-revoke <node> --vault .`

After changes, confirm and return to the menu.

### Sub-flow 3: Integrations

There are two types of integrations: **Claude connectors** (native to Claude Code, managed outside Valence) and **Valence integrations** (configured in `.valence/config.yaml`, used by the Valence MCP server and daemon).

#### Detecting Claude Connectors

Check your available tools in this session for these patterns:

- **Slack** — tools matching `slack_*` (e.g. `slack_send_message`, `slack_search_channels`). If any exist, the Slack connector is active.
- **O365 (Microsoft 365)** — tools matching `outlook_*` or `sharepoint_*` or `chat_message_*` (e.g. `outlook_email_search`, `outlook_calendar_search`). If any exist, the Microsoft 365 connector is active.
- **Notion** — tools matching `notion_*` (e.g. `notion_search`, `notion_fetch`). If any exist, the Notion connector is active.

Show a status table:

| Connector | Status | Capabilities |
|-----------|--------|-------------|
| Slack | Connected / Not connected | Search, read, and send messages |
| O365 | Connected / Not connected | Email, calendar, SharePoint |
| Notion | Connected / Not connected | Search, read, and edit pages |

If a connector is not connected, explain: "Claude connectors are configured in Claude Code settings, not in Valence. Open Claude Code settings to add or manage connectors."

#### Valence Integrations

These are Valence-managed integrations that work independently of Claude connectors (e.g. for background sync, daemon operations):

- **Zoom** — check if `integrations.zoom.client_id` is set in config. If tokens exist, show "Authenticated". If client_id set but no tokens, show "Configured (not authenticated)". Guide: run `zoom_auth`.
- **O365 (Valence)** — check if `integrations.o365.client_id` is set in config. This is separate from the Claude connector — it gives Valence direct API access for background operations. If not configured, guide:
  1. Register an Azure AD app at https://portal.azure.com > App registrations
  2. Enable "Allow public client flows" under Authentication (required for device code flow)
  3. Add API permissions: `Calendars.ReadWrite`, `Mail.ReadWrite`, `Mail.Send`
  4. Copy the Application (client) ID and Directory (tenant) ID
  5. Update `.valence/config.yaml` under `integrations.o365` with `client_id` and `tenant_id`
  6. Run `o365_auth` to authenticate via device code flow

For each, guide the user through configuration if needed, or confirm it's already set up.

### Sub-flow 4: Node Settings

Show current settings and offer to change:
- **Display name** — update in config.yaml
- **Node type** — warn that changing type has sync implications
- **Daemon** — check if daemon service is installed:
  - Run `valence daemon-status --vault .` to check
  - If not installed, offer to install: `valence daemon-install --vault . --port <port>`
  - Explain: the daemon runs sync, file watching, and the HTTP API in the background. It starts automatically on login and restarts on crash.
  - If already installed, offer to uninstall: `valence daemon-uninstall --vault .`

After changes, run `valence refresh-context --vault .` to regenerate CLAUDE.md.

---

## Troubleshooting

- **`valence: command not found`** — pip's scripts directory may not be on PATH. Try `python3 -m valence.cli.main --help`. On macOS: `~/Library/Python/3.x/bin/` or `/opt/homebrew/bin/`.
- **Permission errors on pip** — Use `--user` flag.
- **MCP tools not available** — Restart Claude Code in the vault directory.
- **Skills not showing** — Run `valence init --vault .` to reinstall (delete `.valence/config.yaml` first if it errors).
