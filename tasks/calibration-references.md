---
type: Task
title: Collect and label real fingerboard reference runs
superbee_progress_status: in_progress
generated:
  by: openai/codex
  at: '2026-12-05T05:31:58.706Z'
superbee_updated_by: openai/codex
---
Find or capture footage with known timebase and scale. Label multiple successful and failed flatground ollies, nollies, kickflips and heelflips. Use side views for height and pitch and overhead views for rotation. Save source, stance, direction, pop end, labeled contact events, measurement uncertainty, and permission status. Hold out a group of runs before fitting. Evaluate the first 360-flip samples separately as a combined-motion reference.

## Frame labels and scale

Capture original files with a locked side camera at 120 or 240 fps. Keep a vertical ruler in the board's plane and record the measured deck length. Put a small visible center mark on the board's side to compare its height above its own resting position with the simulator's deck origin. If available, synchronize a second camera above the board using a shared visible moment so yaw and roll landmarks refer to the same attempt.

Save frame indices or source timestamps for load onset, wheel pivot, deck strike, unsupported takeoff, apex, finger catch, and wheel recontact. For each contact, note the last frame before the change and the first frame showing it. Use those bounds directly as uncertainty. Label occlusion or absent events explicitly. Check for retiming or duplicate frames. Record scale uncertainty separately and keep attempts grouped by filming session when splitting data into calibration and held-out groups. Include weak presses, toe-side and heel-side placements, and missed catches in addition to successful repetitions.

## Source scouting

Mike Schneider describes filming *Focusing* at 240 fps. This makes it a candidate for reviewing the order of contacts and finding potentially useful clips. An edited upload can change cadence and lacks a verified calibration scale, so no attempt from it has entered the measured corpus. The original footage and setup dimensions would need verification before using it for time or height scores.

[Original creator's description](https://www.youtube.com/watch?v=3lVcufCb-5M)

## Real tabletop footage reviewed

The Wikimedia Commons original upload *8 last clip....핑거보드* by 뷁구 is licensed CC BY-SA 4.0. The downloaded original matches the publisher's SHA-1 `d2cca586df300c9e1a9bf6276ea4b0b15807f209`. The video stream is VP8 at 640 × 480 with 30 fps presentation and a 1 ms timestamp timebase. The annotated sequences each have 33 or 34 ms between decoded frames. The edited upload has no documented acquisition rate, timing conversion, measured scale, or reliable board identification. Keep these contact observations out of the quantitative calibration split. All four examples are from a single published video and the same view of the tabletop.

Frames are zero-based in the original uploaded WebM. A pair brackets the last frame before or bordering the event and the first visible confirmation. Wider bands reflect motion blur, finger occlusion, or uncertainty about the deck center at apex. The time in the air column is an interval in the published video timeline. Convert the decoded PTS for takeoff and first ground contact into milliseconds. Subtract the latest possible takeoff from the earliest possible touchdown for the lower bound and subtract the earliest takeoff from the latest touchdown for the upper bound.

| Attempt | Takeoff frames | Apparent apex frames | Grip recontact frames | First ground contact frames | Published air interval | Visible outcome |
| --- | --- | --- | --- | --- | --- | --- |
| A | 4068–4070 | 4074–4075 | 4078–4080 | 4079–4081 | 300–433 ms | Upright wheel landing and roll-away |
| B | 4336–4339 | 4340–4343 | Occluded | 4346–4348 | 234–400 ms | Deck edge hits and the deck settles upside down |
| C | 4473–4475 | 4477–4479 | 4480–4482 | 4481–4483 | 200–333 ms | Upright wheel landing and roll-away |
| D | 5109–5112 | 5111–5113 | Occluded | 5116–5118 | 133–300 ms | Deck side contacts and stays on its edge |

In A and C the observed grip-recontact and ground-contact intervals overlap. The clip cannot resolve whether the fingers touch down before the wheels. In B and D there is no confirmed grip-side catch in the visible frames. Takeoff motion is visible, while the exact deck strike is obscured. Single-view roll, yaw, first-wheel identity and stance are unresolved. Apparent apex describes the projected deck center, without a physical height estimate or assigned trick name.

For reproduction, download the linked original and request `frame=best_effort_timestamp` from `ffprobe` for video stream 0. Index the frames in decoded presentation order. The coordinates and timestamps in this note can be checked without publishing the source video or extracted frames.

[Original video and attribution](https://commons.wikimedia.org/wiki/File:8_last_clip....%ED%95%91%EA%B1%B0%EB%B3%B4%EB%93%9C.webm)
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)

## Higher-speed candidates

Beyond Slow Motion's *1000FPS FINGERBOARDING TRICKS* is a useful contact-order candidate from the filmmaker. Its public teaser includes edits and the acquisition rate for individual takes, time conversion, and physical scale have yet to be verified. Mike Schneider's 240 fps capture remains a candidate from a separate session. Both would benefit from the original flatground takes and a measured deck length or ruler position.

[Beyond Slow Motion original publication](https://www.youtube.com/watch?v=cj_5uulC5hs)
[Mike Schneider original publication](https://www.youtube.com/watch?v=3lVcufCb-5M)

## Frame review command

With FFprobe and FFmpeg available, run `npm run --silent physics:frames -- original.mov 60 95 /tmp/board-frame-review`. The frame range is zero-based and inclusive. This produces contact sheets and `timestamps.json` with the source SHA-256, playback timebase, frame indices and presentation times. Omit the output path for a timestamp report alone.

The command reproduced the Wikimedia clip's frames 4469–4494 and the two contact sheets matched the report. The source SHA-256 is `69a462537139859707b73750e6a633480f8dcd650702073648aff3b37d4f8f6e`. An irregularly spaced test video also preserved its 33, 34, 66 and 67 ms presentation intervals. The source review reports playback times and the physical corpus needs verified acquisition times.

[Frame review tool and documentation](https://github.com/mikec-ai/fingerboard-game/commit/0a87975)

## Additional source screening

Alexander Röth's 2011 *Fingerboarding YEAH RIGHT* publication identifies Tobias Stoll and 1000 fps, and credits Röth with both filming and editing. Sergio Lucea's 2021 publication identifies 1500 fps in its title and credits The Hype Studios. Neither publication documents the frame mapping from camera acquisition to the public edit or a physical scale. The product documentation reviewed for OctoCNC does give a physical deck length, but its embedded clips show fabrication and surface treatment. Guinness World Records reports 128 ollies in 60 seconds, an aggregate repetition count without individual contact times or scale. These sources add leads, with zero eligible takes for quantitative calibration.

The most direct missing evidence is a single original close side clip filmed at 120 or 240 fps, with measured scale in the plane of the deck and weak attempts included alongside clean ones. That would allow the first independent timing check on the wheel pivot, strike and first clear frame. It would establish one session toward the corpus. A later held-out session and overhead view would still be needed for the full target.

[Alexander Röth's publication](https://www.youtube.com/watch?v=bRJKrI43JPc)
[Sergio Lucea's publication](https://www.youtube.com/watch?v=Pw72X01hLUc)
[OctoCNC deck and manufacturing videos](https://www.octocnc.com/fingerboard_F15_Eagle_ollie_octoboard.php)
[Guinness World Records repetition count](https://www.guinnessworldrecords.com/news/2024/01/eleven-year-old-fingerboarding-pro-can-perform-128-ollies-in-one-minute-763500)
