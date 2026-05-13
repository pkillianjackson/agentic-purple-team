---
name: nightly-review
description: Use as a scheduled Oz cloud agent (or ad-hoc) to review the most recent engagement.jsonl, summarize what techniques were exercised, and surface coverage gaps for the blue team. Designed to run without the lab attached.
---

# Nightly Review

## When to use
Run this skill on a schedule (typically nightly or weekly) to keep the blue team informed about what the purple-team agents have been exercising.

This skill does NOT need the lab to be running. It operates purely on the engagement state files that have been checked into the repository, so it can run in any Oz environment that has the repo cloned.

## Inputs
- `state/engagement.jsonl` — the append-only log of every action taken by the purple-team skills
- `state/credentials.json` — the credential ledger
- `state/assets.json` — the asset inventory

## Outputs
- `state/nightly-review.md` — a markdown summary suitable for posting to Slack, Linear, or a security ticket queue
- A short chat summary aimed at a SOC manager

## Recommended TTP framing
- Tactic: Defensive (this skill IS the blue-team feedback loop)
- ATT&CK is referenced but no offensive techniques are executed by this skill

## Instructions
1. Read all three state files.
2. Aggregate `engagement.jsonl` by:
   - phase (recon-host, recon-ad, atomic-test, ...)
   - mitre_technique_ids
   - outcome (success / failure)
3. If the `mitre-attack` MCP server is available, enrich each technique with:
   - tactic
   - canonical name
   - one or two relevant data sources (for SIEM detection guidance)
   - one or two recommended mitigations
4. Compute a small set of headline numbers:
   - total actions in the most recent engagement window (default: last 24h, configurable)
   - distinct techniques exercised
   - distinct hosts touched
   - distinct credentials recovered
5. Produce `state/nightly-review.md` with this shape:

```
# Purple-Team Nightly Review — <date>

## Summary
- <N> actions in the last 24h
- <K> distinct ATT&CK techniques exercised
- <M> hosts touched: <list>
- <C> credentials recovered

## Techniques exercised
| ATT&CK | Name | Tactic | Count | Detection (data source) |
| --- | --- | --- | --- | --- |
| T1059.004 | Unix Shell | Execution | 1 | Process: Process Creation |
| ... | ... | ... | ... | ... |

## New credentials recovered
- svc_backup (validated against ws01, ws02)
- ...

## Recommended detections to verify
- Does Sysmon/auditd flag T1059.004 process creation?
- Are LDAP search anomalies for `objectClass=inetOrgPerson` alerted?
- Is `sshpass` use detected on internal hosts?

## Recommended hardening
- Rotate weak service-account passwords (svc_backup, svc_sql)
- Remove plaintext credentials in `/home/svc_backup/backup_jobs/README.txt`
- Disable password auth on member workstations where keys would suffice
```

6. Print a short summary to chat (3–5 bullets max) suitable for a Slack message:
   - "Nightly run touched X techniques across Y hosts."
   - "New finding: Z."
   - "Detection gap: ..."
7. Open a pull request with the generated report:
   - Create a branch named `nightly-review/<date>` (e.g. `nightly-review/2026-05-04`).
   - Commit the updated `state/nightly-review.md` (and any other changed state files).
   - Push the branch and open a PR targeting `main`.
   - Use the title `Purple-Team Nightly Review — <date>`.
   - Include the short summary from step 6 in the PR description.

## Style
- This skill speaks to defenders. Be operational and forward-looking.
- Lead with the headline. Tables for the bulk content.
- If there is nothing new since the previous review, say so plainly. Don't pad.

## Example prompts
- "/nightly-review"
- "Generate the nightly purple-team review for today"
- (As a scheduled Oz agent) "Run nightly purple-team review and post the summary"
