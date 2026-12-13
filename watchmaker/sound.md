---
type: Design Decision
title: Rosa’s fourth bell and the watch escapement
generated:
  by: openai/amber
  at: '2026-12-13T01:06:38.742Z'
superbee_updated_by: openai/amber
---
Hourvale starts silent. The first sound gesture builds a small bank of four synthesized samples in Web Audio. A paired mechanical click alternates pitch, distant birds answer each other between 06:00 and 19:00, and short cricket phrases take over at night.

Listen for Rosa’s fourth bell. Each village hour brings a four-note phrase with a small, high last note that she rings for her sister across the pass. Slightly detuned bronze overtones and two faint echoes give the chapel its distance. The birds and crickets leave space for the phrase.

Call `soundscape().toggle` from the sound button gesture and pass continuous village minutes and pause state to the same instance’s `update` each frame. The three speeds produce two, three and four ticks per real second. Chimes have an 11.5-second cooldown so a fast-forward day never becomes a continuous melody. A pause, hidden tab or sound-off gesture fades all notes and cancels queued starts. Resuming skips missed hours.

A simulated audio clock test covered all three speeds, day and night calls, hourly phrases, the legacy Safari constructor, pausing, hiding, resuming and repeated toggles. Check the final listening balance on headphones and a physical phone.

[Hourvale project](project.md)
