---
type: Project Plan
title: Playtest feedback and web publishing
generated:
  by: openai/codex
  at: '2026-12-05T02:59:59.806Z'
superbee_updated_by: openai/codex
---
## A repeatable phone playtest for every change to feel

Pick one question per build. For example, does the shorter catch window make a low kickflip feel more intentional? For an A/B test, put two labeled tuning presets in the same build with the same board, spot and challenge. Change one variable. Ask each player to try both for about a minute on their own phone. Alternate which version goes first across testers. Use repeatable tasks such as landing several straight ollies from the tape, calling a low kickflip, and entering and exiting the straight rail cleanly.

Ask what the player meant to do, what happened, and which version they would keep playing. Watch whether their misses become understandable and whether they can adjust the next attempt. Record device and browser, build revision, control profile, rail layout and the specific attempt. Use iPhone Safari and Android Chrome for milestones that change controls or performance. A desktop or emulated touch pass can catch regressions before those sessions.

## Give agents a way to reproduce a player's run

Build a playtest mode with a visible commit/build ID, a fixed starting spot, quick reset, and an explicit Export Last Run action. Keep the raw capture on the device until the player chooses to share it. Export a small versioned file containing:

- Build revision, physics tune, mode, park layout, seed and spawn.
- Timestamped, normalized game inputs and their simulation ticks.
- Board snapshots and key events such as tail contact, takeoff, catch, rail contact and stable roll-away.
- Coarse frame timing and browser/device information the tester chooses to share.

An agent should be able to load a trace, replay it through the fixed-step sim, and tell where timing or contact diverged. On the same build, check repeatability under different render frame schedules. Across browsers and after physics changes, compare the relevant events and reasonable deviations. Keep intentional changes explicit in the comparison. Smoke tests should cover startup, retry, pointer cancellation, orientation changes, and a small set of recorded lines. Human hands on real phones decide whether the result feels right.

For a report, the player can give us the visible build ID and one sentence, such as “I tried a low kickflip and it floated past the rail.” The local trace export is optional. Store the build ID, production deployment version and commit, summarized observations, expected and actual results, evidence references and the next experiment in Superbee. Keep raw tester recordings outside the public board unless the tester explicitly shares them for publication. Link the relevant task or PR so another agent can reproduce the attempt, make the change, and run the same comparison. Promote a tuning change after a phone retest supports it and the baseline lines still work. If preference differs or evidence is thin, document what remains uncertain and run a more focused comparison.

## Production-only playtest deployment

Use Cloudflare Workers Static Assets with Git-connected Workers Builds once the game has a playable static build. Cloudflare recommends Workers for new static sites. Connect the existing GitHub repository to a user-owned Cloudflare project. Run the game build, point Wrangler's static assets directory at the output (for example Vite's `dist`), and deploy with `wrangler deploy`. The Three.js game runs in the browser and the initial deployment only needs static assets.

Use one stable public `workers.dev` URL for both playtesting and release. Select `main` as the production branch and turn off preview builds for other branches. `board` holds the Superbee planning bundle. It is currently the only branch, so explicitly select `main` when the code branch exists. Confirm `main` is the GitHub default when the project code is published.

Ship test builds after a basic smoke test and verify the displayed build ID, landscape load and restart on the live URL. Record the build ID, Git commit and Worker deployment version in Superbee so reports survive updates to the live URL. Compare tuning presets inside the same build when useful. If a deployment breaks basic play, roll back to the last working Worker version and record the rollback.

[Cloudflare guidance for new static sites](https://developers.cloudflare.com/pages/)
[Workers Static Assets](https://developers.cloudflare.com/workers/static-assets/)
[Workers Builds branch controls](https://developers.cloudflare.com/workers/ci-cd/builds/build-branches/)
[Workers rollbacks](https://developers.cloudflare.com/workers/versions-and-deployments/rollbacks/)

[gameplay design](gameplay-design.md)
