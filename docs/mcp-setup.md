# MITRE ATT&CK MCP setup

The Skills work without any MCP server, but they can use the MITRE ATT&CK knowledge base directly when one is configured. This makes the agent's TTP selection and the final report much richer — every action carries an ATT&CK ID with the official tactic, mitigations, and data sources attached.

## Recommended server
**[stoyky/mitre-attack-mcp](https://github.com/stoyky/mitre-attack-mcp)** — read‑only access to the official STIX bundle, ~50 query tools (techniques, groups, software, mitigations), and a Python implementation that's easy to install.

Other options that also work:
- [Montimage/mitre-mcp](https://github.com/montimage/mitre-mcp) — HTTP transport, multi‑domain (Enterprise / Mobile / ICS).
- [imouiche/complete-mitre-attack-mcp-server](https://github.com/imouiche/complete-mitre-attack-mcp-server) — npx‑installable, broader tool surface.

If you already have a security‑focused MCP server in your environment (OpenCTI, BloodHound, etc.), it can replace or augment this one. The Skills only require *some* way to look up an ATT&CK technique by ID.

## Installing the recommended server

```sh
# Requires python 3.10+ and pipx
pipx install git+https://github.com/stoyky/mitre-attack-mcp
```

This installs the `mitre-attack-mcp` command, which speaks MCP over stdio.

## Adding the server to Warp

In Warp, open `Settings → AI → MCP servers → Add server` and add:

```json
{
  "name": "mitre-attack",
  "command": "mitre-attack-mcp",
  "args": []
}
```

Warp will start the server on demand and surface its tools to the agent.

To confirm it's wired up, ask the agent:

> "What MCP tools do you have available? Then look up T1059.001 and tell me its tactic and the recommended mitigations."

## How the Skills use the MCP server

The Skills in `.agents/skills/` reference the MCP opportunistically. For example:

- `recon-ad` justifies its enumeration steps with `T1087.002` and `T1069.002`, and cites the MCP server for tactic + detection data.
- `atomic-test` enriches each test with the technique's full ATT&CK record before execution.
- `report` uses the MCP server to attach mitigations and data sources to every executed technique in the final markdown report.

If the MCP server is unavailable at run time, the Skills note that ATT&CK enrichment is approximate (drawn from the agent's training data) and proceed.

## Stretch idea: add a BloodHound MCP for v2

If you build out the lab with a real Samba AD DC and a BloodHound CE instance, swapping in a BloodHound MCP server lets the agent ask questions like "what's the shortest path from `svc_backup` to a member of `DomainAdmins`?" and get back a structured attack path. Powerful, but it adds neo4j + bloodhound to the lab stack — keep this out of v1 unless you have time to debug it.
