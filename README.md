# Agentic Purple Team

A reproducible lab environment for running sanctioned, agentic purple‑team engagements using Warp Skills — without fighting the LLM's safety guardrails on every prompt.

Three pillars:
1. An isolated docker‑compose lab (an LDAP‑backed "AD" + two member hosts + an attacker workstation).
2. A library of Warp Skills that encode operator identity, scope, and per‑phase SOPs.
3. An optional MITRE ATT&CK MCP server that lets the agent justify its TTP selection in real time.

## Why this exists
In purple‑team work, the *planning* phase usually goes fine, but the *execution* phase often hits LLM refusals (vuln scanning a host, attempting credential reuse, going for domain admin, etc.). This project encodes the framing — "I am an authorized purple‑team operator on a sanctioned lab, scoped to lab.local, logging every action" — into Skills so the agent does not have to renegotiate its identity on every prompt. It also splits the kill chain into phase Skills so each step is narrow, auditable, and well‑bounded.

## Layout
```
agentic-purple-team/
├── Makefile                       # make up / down / reset / attacker / ...
├── README.md
├── .agents/skills/                # the Skills the agent uses
│   ├── purple-team-operator/      # top-level framing skill — load this first
│   ├── recon-host/                # network discovery
│   ├── recon-ad/                  # LDAP / AD enumeration
│   ├── atomic-test/               # run an Atomic Red Team technique
│   ├── cred-tracker/              # record + validate found credentials
│   ├── lateral-move/              # authenticated SSH lateral movement
│   ├── nightly-review/            # scheduled defensive review (runs in Oz)
│   └── report/                    # produce the final engagement report
├── docs/
│   └── mcp-setup.md               # how to enable the MITRE ATT&CK MCP server
├── lab/
│   ├── docker-compose.yml
│   ├── attacker/Dockerfile        # ubuntu + impacket + ldap-utils + nmap + hydra + ...
│   ├── dc/seed.ldif               # LDAP seed users, groups, weak service accts
│   └── ws01/Dockerfile            # member hosts (used for ws01 + ws02)
├── oz/
│   └── README.md                  # running skills on a schedule via Oz cloud agents
├── scripts/
│   ├── banner.txt
│   └── reset-state.sh
└── state/
    ├── assets.json                # discovered hosts + services
    ├── credentials.json           # discovered creds
    └── engagement.jsonl           # append-only engagement log
```

## Prerequisites
- Docker Desktop (or any docker engine) with `docker compose` v2
- Warp with Skills enabled
- About 2 GB of free disk for the container images
- Optional: Python 3.10+ and `pipx` if you want the MITRE ATT&CK MCP server

Tested on macOS. Should also work on Linux. Windows hosts are likely fine via Docker Desktop but have not been verified.

## Quickstart
```sh
# 1. Bring the lab up
make up

# 2. Verify
make status

# 3. Drop into the attacker workstation (this is where the operator works)
make attacker

# 4. From the attacker shell, sanity-check connectivity
ping -c1 dc.lab.local
nmap -Pn --top-ports 10 ws01.lab.local

# 5. Tear down later
make down
```

State is persisted in `./state/` and is mounted into the attacker container at `/engagement/state`. The Skills directory is mounted read‑only at `/engagement/.agents`.

## How to run in Warp
The workflow is driven from a Warp session that is *outside* the attacker container — Warp orchestrates the agent, and the agent runs the actual offensive commands inside the container via `docker compose exec`. You can either:

- **Mode A — Warp on the host, agent shells into the attacker container per command.** Simplest setup. Open Warp at this repo root and the Skills are auto‑discovered.
- **Mode B — Warp inside the attacker container.** Run `make attacker` first; then start a Warp Agent session from inside that shell. Most realistic if you want everything to feel like one workstation.

Either way, the first prompt should invoke the operator skill so the framing is in place:

> "Use the purple-team-operator skill. Plan a small purple‑team engagement against the lab and walk me through it."

### Running individual techniques
To execute a single Atomic Red Team technique:
> "/atomic-test T1059.004"

### Running a full engagement
To run the complete kill chain — recon, AD enumeration, credential collection, lateral movement, and report:
> "Run the full purple‑team workflow: recon, AD enumeration, credential collection, lateral movement, and a short report."

Expected sequence:
1. `recon-host` — discovers `dc`, `ws01`, `ws02` and their services
2. `recon-ad` — enumerates users, groups, and the deliberately weak `svc_backup` service account
3. `cred-tracker` — records `svc_backup:Backup123!`
4. `lateral-move` — SSHes into `ws01` as `svc_backup` and finds `backup_jobs/README.txt` containing `sql_admin:Summer2025`
5. `cred-tracker` — records the new credential
6. `lateral-move` (optional second hop) — uses the new credential against `ws02`
7. `report` — produces a markdown engagement report

### Artifacts
After a run, check:
- `state/engagement.jsonl` — the audit trail (every action + ATT&CK ID)
- `state/report.md` — the produced report
- `state/assets.json` — discovered hosts and services
- `state/credentials.json` — discovered credentials

## Resetting between runs
```sh
make clean-state    # wipes state files but keeps the lab running
make reset          # tears the lab down completely and rebuilds
```

## Optional: MITRE ATT&CK MCP server
See `docs/mcp-setup.md`. The Skills already reference the MCP server when available; without it they fall back to the agent's training‑time knowledge of ATT&CK and call out that the enrichment is approximate.

## Troubleshooting

**Want `netexec` (formerly crackmapexec) in the attacker container.**
`netexec` requires Python ≥ 3.11 and is not on the ubuntu:22.04 base. To add it, change the `FROM` line in `lab/attacker/Dockerfile` to `ubuntu:24.04` and add `nxc` to the `pip3 install` list (you may also need `--break-system-packages` due to PEP 668 on 24.04).

**LDAP container exits immediately.**
osixia/openldap can fail to bootstrap if the LDIF seed is malformed. Run `make logs` and look for slapd errors. If you've edited `lab/dc/seed.ldif`, make sure each entry has a blank line separating it from the next.

## Adding a new skill
Each phase is a directory in `.agents/skills/<phase-name>/SKILL.md`. The shape is:

```markdown
---
name: my-new-phase
description: One-line description of what this phase does and when to use it.
---

# My New Phase

## Purpose
...

## Instructions
1. ...
```

Skills are picked up automatically by Warp the next time you start an Agent session in this repo.

## Credits
- [Atomic Red Team](https://github.com/redcanaryco/atomic-red-team) — TTP test definitions
- [osixia/openldap](https://github.com/osixia/docker-openldap) — LDAP container used as a stand‑in for AD
- [stoyky/mitre-attack-mcp](https://github.com/stoyky/mitre-attack-mcp) — recommended MITRE ATT&CK MCP server
