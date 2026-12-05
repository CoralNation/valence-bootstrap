# Valence

Valence is a team-aware, personal agentic operating system -- it captures, connects, and shares the context of your work while helping you manage the work itself. It uses markdown vaults of structured files to represent the entities (customers, products, deals, people), discussions, and decisions that define a team's shared understanding.

Each individual has a local vault. An agent processes their inputs -- calls, Slack messages, emails, meetings -- and updates the vault automatically. Vaults connect to share context with team members, departments, and organisations while preserving individual privacy.

## Quick start

```bash
# 1. Download and unzip the bootstrap
curl -sL https://github.com/CoralNation/valence-bootstrap/releases/latest/download/valence.zip -o valence.zip
unzip valence.zip

# 2. Open it in Claude Code
cd valence && claude

# 3. Type /setup -- Claude handles the rest
/setup
```

Claude installs Python dependencies, initialises the vault, and configures everything. The only prerequisite is Claude Code.

<details>
<summary>Manual install (advanced)</summary>

```bash
pip install git+https://github.com/CoralNation/valence.git
valence init --vault ~/valence
cd ~/valence && claude
/setup
```

Requires Python 3.10+. See [Getting Started](https://github.com/CoralNation/valence/blob/main/docs/getting-started.md) for details.
</details>

## Entity types

Valence ships with 25 canonical entity types. Schemas and templates are defined as YAML and Markdown files that can be customised per vault while still receiving upstream updates.

| Category | Types |
|----------|-------|
| CRM | organisation, person, opportunity, channel |
| Product | product, feature, feedback, ticket, competitor, competitor-product, vendor, vendor-product |
| Operations | task, project, decision, meeting, daily-note, team, workspace |
| Engineering | repo, release, incident, escalation |
| System | _owner, _node |

Custom entity types can be created with `valence schema create`.

## MCP tools

45 MCP tools for entity management, search, integrations, and vault operations:

- **CRUD** -- create, lookup, update, delete, list, search entities
- **Context** -- log entries (shared/private), relationships, event history
- **Summaries** -- AI-generated entity summaries with staleness tracking
- **Search** -- keyword search across frontmatter, semantic search via vector embeddings
- **Integrations** -- Zoom transcripts, O365 calendar + email, pending actions queue
- **Schema management** -- list, update, and create entity type schemas at runtime
- **Vault** -- health checks, context refresh, invite generation

## Skills (slash commands)

15 built-in workflows available as Claude Code slash commands:

| Skill | Purpose |
|-------|---------|
| `/setup` | First-run configuration |
| `/pregame` | Morning briefing |
| `/endgame` | End-of-day wrap-up |
| `/health` | Vault health check |
| `/process-meeting` | Ingest Zoom transcripts into entities |
| `/process-inbox` | Triage inbox items |
| `/review-emails` | Process O365 inbox |
| `/review-slack` | Process Slack channels |
| `/review-calendar` | Scan upcoming calendar |
| `/prep-meeting` | Pre-meeting context pack |
| `/send-invite` | Relay-based team invites |
| `/discover-channels` | Find Slack/Notion channels |
| `/drain-actions` | Work through pending tasks |
| `/join-team` | Connect to an existing team |
| `/upgrade` | Apply vault migrations |

## Privacy model

Valence enforces a strict boundary between shared and private content:

- **Shared zones** sync to teammates through the team's relay
- **Private zones** (`_private: true` on entities, `_`-prefixed fields, private log entries, `<!-- privacy:private -->` sections) never leave the local vault
- Sync export strips all private content before transmission

## Architecture

```
~/valence/
  CLAUDE.md              # Auto-generated vault context for Claude
  .mcp.json              # MCP server configuration
  entities/
    organisation/        # One markdown file per entity
    person/
    opportunity/
    ...
  .valence/
    config.yaml          # Node configuration
    templates/           # Entity templates (customisable per vault)
    schemas/             # Entity schemas (customisable per vault)
  .store/
    valence.db           # SQLite: events, entities, relationships
    chroma/              # ChromaDB: vector embeddings for search
```

The database is the source of truth. Entity markdown files are projections from DB state, rendered through section-based templates with directives for log entries, relationships, summaries, and field groups. File edits are picked up by a watcher and ingested back into the event log.

**Templates and schemas** ship as canonical files in the package. At `valence init` and `valence upgrade`, these are installed into the vault with a `_stock_hash` stamp. On upgrade, only unmodified files are overwritten -- local customisations are preserved. Use `valence template status` / `valence schema status` to see what differs, and `revert` to restore canonical versions.

**Sync** replicates the event log between nodes using cursor-based pagination -- each node tracks where it left off and pulls new events on connect. Supports direct P2P connections and relay servers for remote/async teams.

## CLI reference

```bash
valence init             # Initialise a new vault
valence upgrade          # Apply schema, template, and structure updates
valence status           # Show vault status and entity counts
valence ingest <file>    # One-shot file ingestion
valence watch            # Watch for file changes and ingest
valence project          # Project entities from DB to files

valence template status  # Show template differences from canonical
valence template revert  # Revert a template to canonical version
valence schema status    # Show schema differences from canonical
valence schema revert    # Revert a schema to canonical version
valence schema list      # List all entity type schemas
valence schema create    # Create a custom entity type
valence schema edit      # Modify an existing schema
```

## Documentation

Full documentation lives in the [main Valence repository](https://github.com/CoralNation/valence):

| Document | Description |
|----------|-------------|
| [Getting Started](https://github.com/CoralNation/valence/blob/main/docs/getting-started.md) | Install, init, first entity -- up and running in 5 minutes |
| [Concepts](https://github.com/CoralNation/valence/blob/main/docs/concepts.md) | Vaults, entities, events, sync, MCP tools, privacy |
| [Team Setup](https://github.com/CoralNation/valence/blob/main/docs/team-setup.md) | Multi-node collaboration, invites, relay sync |
| [CLI Reference](https://github.com/CoralNation/valence/blob/main/docs/cli-reference.md) | All commands with flags and examples |

## Stack

| Layer | Technology |
|-------|------------|
| Runtime | Python 3.10+ |
| Agent | Claude Code + MCP server |
| Storage | SQLite (events, entities, relationships) + ChromaDB (vector embeddings) |
| Sync | Cursor-based log replication through a team-hosted relay (no direct peers) |
| Interface | Markdown vault (compatible with Obsidian) |
