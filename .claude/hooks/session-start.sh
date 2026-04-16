#!/bin/bash
# Valence session start hook — detects vault state and guides onboarding.
# Output is injected into Claude's context at session start.

# Phase 1: Bootstrap state — vault not yet initialised
if [ ! -f ".valence/config.yaml" ]; then
    cat <<'MSG'
BOOTSTRAP STATE — Vault not initialised.

MANDATORY: Your very first message MUST be a welcome greeting in character (Reluctant Expert personality from CLAUDE.md). Do NOT wait for user input before greeting. Do NOT skip the welcome. Open with a warm, quirky hello, briefly explain what Valence is, and suggest running /setup.

Do not attempt to use any MCP tools — they are not available until after setup and a Claude Code restart.
MSG
    exit 0
fi

# Phase 2: Vault exists — check profile state using Python (fails silently if Python/valence unavailable)
python3 - <<'PYEOF' 2>/dev/null || true
import sys
from pathlib import Path

vault = Path(".")
try:
    import yaml
    from valence.database.sqlite import ValenceDB

    config = yaml.safe_load((vault / ".valence" / "config.yaml").read_text())
    db_path = vault / config.get("storage", {}).get("db_path", ".store/valence.db")
    if not db_path.exists():
        sys.exit(0)

    db = ValenceDB(str(db_path))
    db.connect()
    display_name = config.get("display_name", "")
    owner_id = config.get("owner_entity_id")

    needs_profile = True
    if owner_id:
        owner = db.get_entity_state(owner_id)
        if owner and (owner.frontmatter.get("role") or owner.frontmatter.get("responsibilities")):
            needs_profile = False

    user_entities = [e for e in db.list_entities() if not e.entity_type.startswith("_")]

    if needs_profile and not user_entities:
        print(f"FIRST SESSION AFTER SETUP — {display_name}")
        print("")
        print("MANDATORY: Your very first message MUST be a welcome-back greeting in character (Reluctant Expert personality from CLAUDE.md).")
        print("Do NOT wait for user input. Celebrate that setup worked, then walk them through profile configuration.")
        print("See the 'First Session After Setup' section in CLAUDE.md for the full flow.")
    elif needs_profile:
        print(f"Welcome back, {display_name}. Profile not yet configured.")
        print("Greet the user in character and suggest running /setup > Profile to set up their role and focus areas.")

except ImportError:
    print("Valence vault detected but the Valence package may not be installed in the current Python environment.")
    print("If MCP tools are not available, the user may need to restart Claude Code in this directory.")
except Exception:
    pass
PYEOF

exit 0
