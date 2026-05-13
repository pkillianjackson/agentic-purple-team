# Oz cloud agent — automation examples

The skills in `.agents/skills/` aren't tied to the local terminal — the same files run identically when triggered by Oz (Warp's cloud-agent platform), on a schedule or via webhook. This directory documents how.

## Prerequisites
- The `oz` CLI installed and authenticated (run `oz auth login` once, or set `WARP_API_KEY`)
- An Oz environment that has this repository checked out
- The repo pushed to a git host accessible from Oz (GitHub, GitLab, etc.)

## Targeted skill
[`nightly-review`](../.agents/skills/nightly-review/SKILL.md). It is a *defensive* skill — it consumes the engagement state produced by a prior local run and produces a markdown digest. It does not touch the lab. This makes it safe to run in any Oz environment without dragging the lab containers along.

## Step 1 — Find your environment ID

```sh
oz environment list --output-format text
```

Pick the environment that has this repo checked out. Note its ID (looks like `env_abc123` or similar).

For the rest of this README, `$ENV_ID` refers to that environment.

## Step 2 — Run the skill ad-hoc once

```sh
oz agent run-cloud \
  --environment "$ENV_ID" \
  --skill "<owner>/<repo>:nightly-review" \
  --prompt "Review activity from the last 24 hours and produce the nightly digest."
```

Replace `<owner>/<repo>` with the actual repo owner and name (e.g., `your-org/agentic-purple-team`).

`oz` will print a run ID. Check status with:

```sh
oz run get <run-id> --output-format text
```

The agent will produce `state/nightly-review.md` inside the Oz environment, attached as an artifact on the run page.

## Step 3 — Schedule the skill nightly

```sh
oz schedule create \
  --cron "0 13 * * *" \
  --environment "$ENV_ID" \
  --skill "<owner>/<repo>:nightly-review" \
  --prompt "Review the last 24 hours of purple-team activity and post the digest."
```

`0 13 * * *` is 13:00 UTC daily — adjust to taste. List schedules with:

```sh
oz schedule list --output-format text
```

## Step 4 — Wire to a webhook (optional, stretch)

If you'd rather trigger the agent on a GitHub event (e.g., a new advisory dropped, a PR labeled `red-team`), use the `warpdotdev/oz-agent-action` GitHub Action — see the `oz-platform` skill bundled in Warp for the full workflow snippet.

## Running the offensive lab in Oz

The lab uses docker-compose with four containers; running it cleanly inside an Oz environment requires docker-in-docker. Two paths if you want to go there:
- Build a custom Oz environment image that includes the lab containers.
- Stand the lab up in a long-lived test cluster and have the Oz agent SSH into a fixed attacker host instead of `docker compose exec`.
