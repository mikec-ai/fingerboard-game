---
type: Project Plan
title: Playtest feedback and web publishing
generated:
  by: openai/codex
  at: '2026-12-05T02:58:05.859Z'
superbee_updated_by: openai/codex
---
## A repeatable phone playtest for every change to feel

Pick one question per build. For example, does the shorter catch window make a low kickflip feel more intentional? Publish two labeled variants with the same board, spot and challenge. Change one variable. Ask each player to try both for about a minute on their own phone. Alternate which version goes first across testers. Use repeatable tasks such as landing several straight ollies from the tape, calling a low kickflip, and entering and exiting the straight rail cleanly.

Ask what the player meant to do, what happened, and which version they would keep playing. Watch whether their misses become understandable and whether they can adjust the next attempt. Record device and browser, build revision, control profile, rail layout and the specific attempt. Use iPhone Safari and Android Chrome for milestones that change controls or performance. A desktop or emulated touch pass can catch regressions before those sessions.

## Give agents a way to reproduce a player's run

Build a playtest mode with a visible commit/build ID, a fixed starting spot, quick reset, and an explicit Export Last Run action. Keep the raw capture on the device until the player chooses to share it. Export a small versioned file containing:

- Build revision, physics tune, mode, park layout, seed and spawn.
- Timestamped, normalized game inputs and their simulation ticks.
- Board snapshots and key events such as tail contact, takeoff, catch, rail contact and stable roll-away.
- Coarse frame timing and browser/device information the tester chooses to share.

An agent should be able to load a trace, replay it through the fixed-step sim, and tell where timing or contact diverged. On the same build, check repeatability under different render frame schedules. Across browsers and after physics changes, compare the relevant events and reasonable deviations. Keep intentional changes explicit in the comparison. Smoke tests should cover startup, retry, pointer cancellation, orientation changes, and a small set of recorded lines. Human hands on real phones decide whether the result feels right.

For a report, the player can give us a link and one sentence, such as “I tried a low kickflip and it floated past the rail.” The local trace export is optional. Store build links, summarized observations, expected and actual results, evidence references and the next experiment in Superbee. Keep raw tester recordings outside the public board unless the tester explicitly shares them for publication. Link the relevant task or PR so another agent can reproduce the attempt, make the change, and run the same comparison. Promote a tuning change after a phone retest supports it and the baseline lines still work. If preference differs or evidence is thin, document what remains uncertain and run a more focused comparison.

## Proposed host and branch layout

Use Cloudflare Pages with GitHub integration once a playable static build exists. The game runs client-side and can deploy the static output, for example Vite's `dist` after `npm run build`. Use a user-owned Cloudflare project connected to the existing repository. Authorize the GitHub integration once. The setup should use explicit branch controls:

- `main` is the production branch and supplies the stable public game link.
- `playtest` has a moving preview URL for the latest build the user should test. Pin a feedback report to the deployment-specific link and build ID.
- Select additional feature branches for comparisons when needed. Exclude `board`, which holds Superbee's planning bundle.
 
The GitHub repository currently has only the `board` branch. When we create the game branch, explicitly select `main` as the production branch and set it as the repository default so the board stays discoverable beside the code. Cloudflare Pages previews are public by default. Share the link directly for early testing and configure Cloudflare Access for previews if the project needs restricted access. GitHub Pages via Actions is a lower-setup alternative for one public link in the existing GitHub project.

[Cloudflare Pages Git integration](https://developers.cloudflare.com/pages/configuration/git-integration/)
[Cloudflare Pages preview deployments](https://developers.cloudflare.com/pages/configuration/preview-deployments/)
[GitHub Pages publishing sources](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)

[gameplay design](gameplay-design.md)
