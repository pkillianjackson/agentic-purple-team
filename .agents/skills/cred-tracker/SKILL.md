---
name: cred-tracker
description: Use in the purple-team lab to normalize, store, and retrieve discovered credentials, passwords, or cred hints in state/credentials.json.
---

# Credential Tracker

## Purpose
Maintain a structured, durable record of credentials or credential hints discovered during the engagement.

## Instructions
1. Use `/engagement/state/credentials.json` as the source of truth.
2. Whenever you discover any of the following, record it:
   - plaintext password
   - username/password pair
   - SSH credential
   - LDAP credential
   - service-account hint
   - file-based credential artifact
3. Store each entry with:
   - account
   - secret
   - source
   - target
   - confidence
   - notes
4. Do not invent credentials. Only persist what was actually observed or strongly evidenced.
5. When asked for current creds, summarize the file contents in a compact operator-friendly form.

## Output style
Always answer with:
- newly added entries
- total currently tracked entries
- which credential is most useful for the next phase
