---
name: atomic-test
description: Use in the purple-team lab to select and run a technique from Atomic Red Team, capture execution details, and map the result to MITRE ATT&CK.
---

# Atomic Test

## Purpose
Run one controlled Atomic Red Team technique inside the lab environment and capture the outcome.

## Arguments
If the user provides a technique ID, use it. If not, choose a reasonable safe default such as `T1059.001`.

## Instructions
1. Resolve the requested technique by reading its YAML **from inside the attacker container**:
   ```
   docker exec lab-attacker cat /opt/atomic-red-team/atomics/<TECHNIQUE_ID>/<TECHNIQUE_ID>.yaml
   ```
   Do NOT look for this path on the host — the atomics library lives inside the container only.
2. If the `mitre-attack` MCP server is available, enrich the technique with tactic, detection, and mitigation context before execution.
3. Prefer dry, inspectable execution steps:
   - show the technique metadata (name, GUID, description) from the YAML
   - identify prerequisites
   - run atomic test **#0** (the first test in the YAML's `atomic_tests` array) unless the user explicitly requests a different test index. Run its `executor.command` verbatim (substituting any `#{input}` defaults) via `docker exec lab-attacker sh -c '...'`
4. Capture:
   - command executed (sourced from the YAML, not improvised)
   - stdout/stderr
   - ATT&CK technique ID and `atomic_guid` from the YAML
   - whether the behavior is expected to be detectable
5. Append a JSONL log entry including `source_yaml`, `atomic_guid`, and `atomic_test_index`.
6. Summarize what the blue team should have observed.

## Constraints
- Keep the execution inside the lab
- Avoid destructive variants
- Prefer commands that are fast and deterministic
