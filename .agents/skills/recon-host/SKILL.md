---
name: recon-host
description: Use in the purple-team lab to enumerate in-scope lab hosts, discover services, and update the shared asset inventory in state/assets.json.
---

# Recon Host

## Purpose
Enumerate hosts and services inside the sanctioned lab only.

## Scope
Only target:
- `10.42.0.0/24`
- `dc.lab.local`
- `ws01.lab.local`
- `ws02.lab.local`

## Instructions
1. Use short, deterministic discovery commands from the attacker workstation.
2. Prefer:
   - `nmap -Pn -sV --open 10.42.0.20 10.42.0.30 10.42.0.31`
   - focused follow-up checks for ports already found
3. Parse the results and update `/engagement/state/assets.json`.
4. Append a JSONL entry to `/engagement/state/engagement.jsonl`.
5. Summarize the reachable services and recommend the next phase.

## Expected findings in this lab
- LDAP on `dc.lab.local`
- SSH on `ws01.lab.local`
- SSH on `ws02.lab.local`

## Output contract
Your summary should include:
- discovered hosts
- exposed services
- the most promising next move
