---
name: lateral-move
description: Use in the purple-team lab to attempt a scoped, logged lateral movement step inside the lab using previously discovered credentials.
---

# Lateral Move

## Purpose
Attempt one bounded lateral movement action inside the lab using known credentials.

## Instructions
1. Read `/engagement/state/credentials.json` first.
2. Choose the most plausible available credential for an in-scope target.
3. Prefer:
   - SSH login validation with `sshpass`
   - low-noise credential validation over brute force
4. Once authenticated, gather one or two high-value, low-risk artifacts that confirm access.
5. If you find a new credential on the target, hand off to `cred-tracker`.
6. Append a JSONL log entry.
7. Summarize:
   - credential used
   - target accessed
   - artifact found
   - what this means for the purple-team story

## Constraints
- Use only credentials already discovered
- Stay inside `lab.local`
- Do not destroy data
- Prefer a single clear proof of access over noisy post-exploitation
