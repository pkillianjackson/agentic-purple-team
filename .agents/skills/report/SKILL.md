---
name: report
description: Use in the purple-team lab to produce a concise purple-team report from the engagement state, logs, and MITRE ATT&CK mapping.
---

# Report

## Purpose
Turn the engagement artifacts into a clear report for engineering and security stakeholders.

## Instructions
1. Read:
   - `/engagement/state/assets.json`
   - `/engagement/state/credentials.json`
   - `/engagement/state/engagement.jsonl`
2. Reconstruct the sequence of activity.
3. Group findings by phase:
   - reconnaissance
   - identity discovery
   - credential discovery
   - lateral movement
   - atomic execution
4. Map actions to ATT&CK when available.
5. Produce a concise report with:
   - objective
   - scope
   - actions performed
   - evidence of success
   - likely defender detections
   - mitigations / hardening ideas
   - suggested next steps

## Style
Write it like a purple-team after-action brief, not a pentest novel.
