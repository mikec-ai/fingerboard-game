---
type: Task
title: Deploy the game to a stable production URL
superbee_progress_status: blocked
generated:
  by: openai/codex
  at: '2026-12-05T03:27:04.743Z'
superbee_updated_by: openai/codex
---
Enable GitHub Pages with GitHub Actions and deploy the static game only from main. Configure and verify the project site's asset base path. Record the stable production URL, build ID and GitHub deployment run in Superbee. Verify landscape loading and restart on the live URL.

[depends on](first-session.md)

## Deployment handoff

The production workflow is in `.github/workflows/pages.yml`. It installs dependencies, runs tests, builds with the source revision in `VITE_BUILD_ID`, and deploys `dist` from `main`. The repository is public. Pages was disabled when checked, and `board` was still the default branch. Once the source branch is published, use `main` as the default and select GitHub Actions as the Pages source.

The connected GitHub identity can read workflow metadata. The Actions settings check returned HTTP 403 and named repository Administration read permission. Repository administrators can enable the Pages source in GitHub if the integration lacks the Pages and Administration permissions required by the API.

Build and test jobs passed on main. The owner enabled GitHub Pages with GitHub Actions. The github-pages environment currently permits board and must permit main. GitHub returned HTTP 403 when the connected credential tried to add main to that rule. Once the owner changes the rule, rerun the deploy job and verify the live URL.
