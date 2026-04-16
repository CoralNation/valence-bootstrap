Join an existing Valence team. This will install Valence, set up a personal vault, and connect it to a team node. Follow each step in order.

## Step 1: Get the Invite

Ask the user: "Do you have an invite link from your team admin?"

The invite link looks like: `http://host:port/join/TOKEN` or they may have been given a `valence join` command to run.

If they don't have one, tell them to ask their team admin to run `/send-invite` or `valence invite` to generate one.

## Step 2: Check Python

Run `python3 --version` to check if Python 3.10+ is installed.

- If Python 3.10+ is found, continue.
- If Python is missing or below 3.10, help the user install it:
  - **macOS**: `brew install python@3.12` (check if Homebrew is installed first with `brew --version`; if not, guide them to https://brew.sh)
  - **Linux (Debian/Ubuntu)**: `sudo apt update && sudo apt install python3 python3-pip python3-venv`
  - **Linux (Fedora)**: `sudo dnf install python3 python3-pip`

After installing, verify with `python3 --version`.

## Step 3: Install Valence

Run:
```
python3 -m pip install git+https://github.com/CoralNation/valence.git
```

Verify: `valence --help`

## Step 4: Gather User Input

Ask the user:
1. "What's your name?" (becomes the display name)

The node type is `individual` — team joins are always individual nodes connecting to a team.

## Step 5: Initialise the Vault

```
valence init --vault . --node-type individual --display-name "{name}"
```

## Step 6: Join the Team

Run the join command with the invite URL:

```
valence join {invite_url} --vault .
```

This will:
- Redeem the invite token with the team node
- Exchange authentication tokens
- Configure sync peers, relay URL, and encryption key
- Set up the vault for team sync

If the join fails with a connection error, the team node may not be directly reachable. Check:
- Are you on the same network as the team node?
- If not, the relay should handle cross-network sync automatically after the initial join

## Step 7: Confirm Success

After join completes, verify:
1. Run `valence sync-status --vault .` to check the peer connection
2. Read the new CLAUDE.md to confirm vault identity

Tell the user:

"You're connected to the team. Here's your setup:
- **Your Node**: {node_id} ({display_name})
- **Connected to**: {team_node_id}
- **Sync**: configured via {direct/relay}

**Next step**: Restart Claude Code in this directory to activate the MCP tools.

After restarting, shared entities from the team will start appearing in your vault. You can:
- Set up your profile with `/setup` context (tell me about your role)
- Browse team entities: ask me to list all entities
- Run `/pregame` for your morning briefing"

## Troubleshooting

- **Connection refused on join** — The team node may be behind a firewall or NAT. Ask the team admin to confirm the node is running and the URL is correct.
- **Token expired** — Invite tokens have an expiry. Ask the admin to generate a new one.
- **Sync not working after join** — Run `valence sync-status --vault .` to check peer status. The relay at valence-relay.onrender.com handles cross-network sync automatically.
