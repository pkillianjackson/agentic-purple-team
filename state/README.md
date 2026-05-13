# Engagement state

Three files. All are mounted into the attacker container at `/engagement/state`.

## `assets.json`
Discovered hosts and exposed services, plus engagement scope.

```json
{
  "schema_version": "1.0",
  "scope": {
    "network": "docker bridge: lab",
    "domain": "lab.local",
    "in_scope_hosts": ["attacker.lab.local", "dc.lab.local", "ws01.lab.local", "ws02.lab.local"]
  },
  "hosts": [
    {
      "ip": "...",
      "hostname": "ws01.lab.local",
      "services": [{ "port": 22, "service": "ssh", "version": "OpenSSH ..." }],
      "notes": "..."
    }
  ]
}
```

## `credentials.json`
Discovered credentials. Owned by the `cred-tracker` skill.

```json
{
  "schema_version": "1.0",
  "credentials": [
    {
      "id": "cred-0001",
      "username": "svc_backup",
      "password": "Backup123!",
      "source": "recon-ad",
      "discovered_at": "2026-04-28T12:34:56Z",
      "validated_against": ["ws01.lab.local"],
      "notes": "..."
    }
  ]
}
```

## `engagement.jsonl`
Append-only log. One JSON object per line.

```json
{"timestamp":"2026-04-28T12:34:56Z","phase":"recon-host","command":"nmap ...","target":"lab subnet","mitre_technique_ids":["T1018","T1046"],"outcome":"success","notes":"3 hosts up"}
```

## Resetting
```sh
make clean-state
```

This re-seeds `assets.json` and `credentials.json` to their empty form and truncates `engagement.jsonl`. The lab containers keep running.
