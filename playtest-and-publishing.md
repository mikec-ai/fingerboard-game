---
type: Project Plan
title: Playtest feedback and web publishing
generated:
  by: openai/codex
  at: '2026-12-05T03:00:39.026Z'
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

Use GitHub Pages with a GitHub Actions deployment from `main` for the initial public game. The existing GitHub repository and one production link are enough for early playtesting. The game runs client-side. Build the static site, upload the build output as a Pages artifact, and deploy after the build and basic checks pass. Configure the Vite base for the project site path, expected to be `/fingerboard-game/`, and verify that models, audio and game routes load there. The expected public URL is `https://mikec-ai.github.io/fingerboard-game/`.

Create `main` once the game code exists, make it the default code branch, and select GitHub Actions as the Pages publishing source. Deploy only from `main`. Keep the existing `board` branch for Superbee. Pin reports to the displayed build ID and Git commit, and record the GitHub deployment run. Verify landscape load and retry on the live URL. If a deployment breaks play, redeploy the last working commit. Compare tuning presets within the same build when useful.

Vercel and Netlify also support Vite static sites and Git deployments. Cloudflare recommends Workers Static Assets for new Cloudflare static projects. All three are viable if later needs justify a host change. Keep the initial build portable by producing ordinary static files. GitHub Pages has usage limits for sites primarily directed at facilitating commercial transactions or providing commercial SaaS. Revisit hosting if the game's launch model or technical requirements change.

[GitHub Pages publishing sources](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)
[Vite deployment to GitHub Pages](https://vite.dev/guide/static-deploy.html#github-pages)
[GitHub Pages usage limits](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits)
[Cloudflare guidance for new static sites](https://developers.cloudflare.com/pages/)

[gameplay design](gameplay-design.md)
