---
type: Task
title: Deploy the game to a stable production URL
superbee_progress_status: done
generated:
  by: openai/codex
  at: '2026-12-05T04:09:23.631Z'
superbee_updated_by: openai/codex
---
Enable GitHub Pages with GitHub Actions and deploy the static game only from main. Configure and verify the project site's asset base path. Record the stable production URL, build ID and GitHub deployment run in Superbee. Verify landscape loading and restart on the live URL.

[depends on](first-session.md)

## Deployment handoff

The production workflow is in `.github/workflows/pages.yml`. It installs dependencies, runs tests, builds with the source revision in `VITE_BUILD_ID`, and deploys `dist` from `main`. The repository is public. Pages was disabled when checked, and `board` was still the default branch. Once the source branch is published, use `main` as the default and select GitHub Actions as the Pages source.

The connected GitHub identity can read workflow metadata. The Actions settings check returned HTTP 403 and named repository Administration read permission. Repository administrators can enable the Pages source in GitHub if the integration lacks the Pages and Administration permissions required by the API.

Build and test jobs passed on main. The owner enabled GitHub Pages with GitHub Actions. The github-pages environment currently permits board and must permit main. GitHub returned HTTP 403 when the connected credential tried to add main to that rule. Once the owner changes the rule, rerun the deploy job and verify the live URL.

The owner changed the environment rule to main. GitHub Actions run 47472894856 deployed build bb34d21 to the production URL and the site now serves the game.

[Production playtest](https://mikec-ai.github.io/fingerboard-game/)
[Successful GitHub Actions run](https://github.com/mikec-ai/fingerboard-game/actions/runs/47472894856)

Build f23b741 deployed the Board, Line, and Auto Line flow. It uses direct finger controls, a near-overhead camera, and a screen-direction setting saved on the device. The production build and 11 automated tests passed in GitHub Actions.

[Deployment run](https://github.com/mikec-ai/fingerboard-game/actions/runs/47474862407)

Build 05839a6 deployed overhead board practice with quarter-to-full speed, stance and switch, projected deck contacts, and outcome-based trick recognition. CI passed 18 tests and reported its synthetic physics probes.

[Overhead practice deployment](https://github.com/mikec-ai/fingerboard-game/actions/runs/47477022197)
