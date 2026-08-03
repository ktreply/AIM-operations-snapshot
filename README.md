# AIM Ops Snapshot

A live operations dashboard for AIM Reply, built as a single self-contained Claude desktop **artifact**. It pulls live data from **Float** (resourcing, projects, invoicing), **Absentify** (leave), and **Pipedrive** (sales pipeline) each time it is opened.

## What's in this repo

| File | Purpose |
|------|---------|
| `index.html` | The artifact itself — one self-contained HTML file (inline CSS + JS). This is the source of record. |
| `check.sh` | Verification step: extracts the embedded `<script>` and runs `node --check` on it before any change is shipped. |
| `README.md` | This file. |

## Important: GitHub stores it, the Claude desktop app runs it

GitHub is the **system of record and version history**. It does **not** render the dashboard with live data. The "live" behaviour only happens when the file is loaded as an artifact inside the **Claude desktop app**, where it calls MCP connector tools using the *current user's own* credentials.

No secrets are stored in `index.html` — every connector call runs against whatever MCP servers the running user has configured. Committing this file is safe.

## Running it like the original

To open this and have it work exactly as intended, the running user needs, in their own Claude desktop app:

1. **The artifact** — create an artifact from `index.html` (or drop it into the local Artifacts folder).
2. **The three MCP connectors**, configured with their own credentials carrying equivalent permissions:
   - Float
   - Absentify
   - Pipedrive
3. **The tool allowlist** — the artifact's `mcp_tools` allowlist must contain exactly the tools the HTML calls. The sandbox blocks any un-allowlisted call, which surfaces as a card error like `Tool "X" is not in this artifact's mcp_tools allowlist`.

### Allowlist (derive it from the file, never by hand)

The allowlist must always be derived from the file itself, because each artifact push *replaces* the whole list:

```bash
grep -oE 'mcp__[A-Za-z]+__[A-Za-z_]+' index.html | sort -u
```

As of the current version this yields **13 tools**:

```
mcp__Absentify__list_requests
mcp__Float__create_task
mcp__Float__create_timeoff
mcp__Float__delete_task
mcp__Float__get_people_report
mcp__Float__list_clients
mcp__Float__list_people
mcp__Float__list_projects
mcp__Float__list_tasks
mcp__Float__list_timeoffs
mcp__Float__update_task
mcp__Pipedrive__getDeals
mcp__Pipedrive__getOrganizations
```

## Verifying before a change ships

```bash
./check.sh        # expects: CHECK_OK
```

## Safety note

Some cards can **write** to live Float production data (create/update/delete tasks, create time off). These only ever execute on explicit user confirmation — never automatically on load or refresh.
