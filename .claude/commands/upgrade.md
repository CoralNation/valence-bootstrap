Upgrade an existing Valence installation. Follow each step in order.

## Step 1: Check Current Version

Run `valence --version` or `python3 -m pip show valence` to check the currently installed version.

If valence is not installed, this is the wrong command — suggest `/setup` instead.

## Step 2: Upgrade

Run:
```
python3 -m pip install --upgrade git+https://github.com/CoralNation/valence.git
```

## Step 3: Verify

Run `valence --help` to confirm the upgrade succeeded.

## Step 4: Refresh Vault Configuration

If the user is in a vault directory (check for `.valence/config.yaml`):

```
valence refresh-context --vault .
```

This regenerates CLAUDE.md with any new features or tools.

Also reinstall skills to pick up any new ones:
```
valence init --vault .
```

Note: Re-running init on an existing vault is safe — it preserves the database and config, and only updates templates, skills, and CLAUDE.md.

## Step 5: Confirm

Tell the user:

"Valence has been upgraded.
- **Version**: {new_version}
- **Vault refreshed**: CLAUDE.md and skills updated

If there are new MCP tools available, restart Claude Code to pick them up."
