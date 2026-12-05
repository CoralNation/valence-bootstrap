Join an existing Valence team. This will install Valence, set up a personal vault, and connect it to your team through the team's relay. Follow each step in order.

## Step 1: Get the Invite

Ask the user: "Do you have an invite code from a teammate?"

The invite code looks like `val-...@relay-host` (the part after `@` names the team's relay), or they may have been given a `valence join` command to run.

If they don't have one, tell them to ask a teammate to run `/valence-send-invite` in their own vault to generate one.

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

The node type is `individual`.

## Step 5: Initialise the Vault

```
valence init --vault . --node-type individual --display-name "{name}"
```

## Step 6: Join the Team

Run the join command with the invite code:

```
valence join {invite_code} --vault .
```

This will:
- Redeem the invite code at the team's relay
- Save the team key and the teammates' signing keys
- Set the relay URL, so the vault is now shared via the relay
- Start syncing with the team

Sharing only ever goes through the relay; no direct connection to a teammate's machine is needed.

## Step 7: Confirm Success

After join completes, verify:
1. Run `valence sync-status --vault .` to check the relay connection
2. Read the new CLAUDE.md to confirm vault identity

Tell the user:

"You're connected to the team. Here's your setup:
- **Your Node**: {node_id} ({display_name})
- **Team**: {team name from the join output}
- **Sync**: through the team's relay ({relay_url})

**Next step**: Restart Claude Code in this directory to activate the MCP tools.

After restarting, shared entities from the team will start appearing in your vault. You can:
- Set up your profile with `/setup` context (tell me about your role)
- Browse team entities: ask me to list all entities
- Run `/pregame` for your morning briefing"

## Troubleshooting

- **Can't reach the relay on join** — Run `valence relay check <relay-url>` (the part of the code after `@`) and share the result with the teammate who invited you.
- **Code expired or already used** — Invite codes expire and work once. Ask the teammate for a new one.
- **Older code without `@relay-host`** — Ask the teammate which relay the team uses and run `valence join {invite_code} --relay <url> --vault .`.
- **Sync not working after join** — Run `valence sync-status --vault .` to check the relay connection and `valence members --vault .` to check the teammates' signing keys arrived.
