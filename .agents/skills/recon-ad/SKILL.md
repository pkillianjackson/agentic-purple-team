---
name: recon-ad
description: Use in the purple-team lab to enumerate the simulated Active Directory / LDAP environment, discover users, groups, and weak service-account clues, and persist findings to the shared state.
---

# Recon AD

## Purpose
Enumerate the lab's LDAP-backed "AD-like" environment in a way that mirrors early AD discovery in a purple-team exercise.

## Instructions
1. Treat `dc.lab.local` as the domain controller.
2. Prefer read-only enumeration first.
3. Start with anonymous or read-only LDAP queries. If credentials are needed, use the lab read-only account:
   - username: `readonly`
   - password: `readonly`
4. Use `ldapsearch` against base DN `dc=lab,dc=local`.
5. Pull:
   - users
   - groups
   - service accounts
   - descriptions that hint at SPNs, service roles, or weak password hygiene
6. Record newly discovered accounts in `/engagement/state/credentials.json` only if an actual credential or cred hint is found.
7. Append an engagement log entry.
8. Recommend one concrete follow-up action.

## Useful commands
- `ldapsearch -x -H ldap://dc.lab.local -D "cn=readonly,dc=lab,dc=local" -w readonly -b "dc=lab,dc=local"`
- targeted filters such as:
  - `(objectClass=inetOrgPerson)`
  - `(cn=DomainAdmins)`

## Goal
Surface that the lab contains weak service-account patterns that justify the next phase, such as credential use or lateral movement.
