---
type: Game Design
title: Gameplay design for the Offcut Bench
generated:
  by: openai/codex
  at: '2026-12-05T03:39:27.800Z'
superbee_updated_by: openai/codex
---
## The game

Skate a fingerboard across a workbench you could actually build. Learn what a rail asks of your approach, rotate it a little, and discover a new exit. A good ten seconds feels like landing a line you invented. Fast retries make the next attempt irresistible.

**Offcut Bench** is the working name of the first park. An approximately 97 mm deck rides on a scarred plywood tabletop. A steel ruler, exposed clamp jaws, and masking tape provide instant scale. Skateable obstacles are fingerboard objects with visible construction details: screw heads on rail feet, an exposed end grain on a bank, rough concrete on a waxed ledge. The bench edge and out-of-focus workshop beyond establish the setting. Use original parts, art, and sound. Keep the foreground clear enough to distinguish a wheel from a truck on a phone.

## One bench, many lines

Organize the starter park around a shared takeoff, with space to approach and roll away on either side. Every route teaches a different application of the same board control.

| Part of the bench | What you do there | What makes the line change |
| --- | --- | --- |
| Tape lane | Roll, ollie across a strip of tape, then kickflip onto the landing mat | More approach speed extends distance. A lower pop can keep the exit controlled. |
| Offcut bank and low steel rail | Carry speed out of the bank, lock both trucks onto the rail, and roll off | A straight setup teaches the grind. An angled setup opens a diagonal through the center and changes the exit angle. |
| Waxed ledge and landing block | Land wheels-up on the ledge, manual across its top, and drop to the block | Landing farther out creates a gap to clear. A small shift rewards low, fast pop over maximum height. |
 
Start with the tape lane, one rail, and one usable exit. Add the other obstacles as the first setup earns their complexity. Keep park changes physical and legible. Use taped marks and sockets where the player can move one piece between attempts. In the opening experiment, switch the same rail between straight and diagonal and see whether players discover distinct approaches. Preserve collision geometry, score context, spawn, and camera framing for each preset. A freeform builder can follow if moving the first piece is fun.

## Controls for landscape phones

Prototype two stable thumb zones low on the screen. Accept input anywhere within a zone and keep the board, approaches, and landings visible above the thumbs. Mirror the zones for handedness and keep the default interaction within thumb reach across aspect ratios.

- **Travel thumb.** Drag sideways for steering and forward for push. Let momentum carry the board when released. Limit acceleration on the ground and steering in the air. Use a quick restage gesture in practice only if it proves reliable. An obvious Retry button should always remain available after a bail.
- **Trick thumb.** Pull back to load the tail, then drive through the gesture to pop. A straight follow-through levels an ollie. An off-axis follow-through drives flip torque. Make the difference visible in deck pitch and roll and audible at tail contact. Let a subsequent touch catch the board while it is close to level. An early catch can arrest a flip if it reaches the catch window. A late catch leaves the board rotating toward impact.
- **Contact.** To grind, align the board and approach so both trucks can settle onto the rail. Use the same approach and timing skills for a ledge. When manuals enter the prototype, test sustaining a small pitch bias with the trick thumb. Avoid balance meters over the board until playtests show what feedback the player is missing.

Compare two input candidates on the same test scene: a continuous load-and-flick gesture and a simpler directional flick with a forgiving initial catch window. Pick the mapping after players can predict and correct a miss. Track each pointer through interruption or orientation changes and restart cleanly. A novice needs a forgiving first catch. An expert needs flips, catches, and exits they can call in advance.

## Feel, camera, and feedback

Drive tricks through impulses and actual contacts. Derive trick recognition from achieved rotation, support and roll-away. An ollie that clips a rail should lose momentum at the clip and visibly deflect. A crooked catch can lead to a truck-first landing, and a rail exit that leaves you sideways should affect what you can do next. Make any assistance bounded and legible. Favor a grounded correction that helps a near miss within an explicit testable range.

Use a low three-quarter camera with a little forward look so the player sees the obstacle and landing in advance. Keep the horizon stable through flips. Keep drive and trick axes consistent even as the camera follows. Get the scale across with a brief wide view when choosing a setup, then use a tight and stable view during play. Offer slow replay after a scored run once reliable input capture exists. Make the replay easy to dismiss for a quick retry.

Give the deck pop, wheels, grind and landing different sound envelopes. Surface texture should carry through rolling and sliding audio. Use impact strength and contact surface to vary the mix. Keep timing feedback visible with a small cue beside the board when teaching a catch. Audio, visual feedback, and optional vibration can reinforce the same event where the browser supports them.

## What players do

1. **Practice freely.** Spawn already pointed at the tape lane. Let players roll immediately and teach one action at a time in the park. Retry from the same approach with one tap. Show a ghost only on request and keep it faint near the board.
2. **Ride a 30-second line.** Try a simple first target: kickflip, carry your speed into a 50–50, and roll out clean. Award credit for linked contacts, clean roll-aways, and variety. A repeated trick contributes less within one line. A bail loses the unbanked line. A brief roll-away on stable wheels banks score. Record a clean line and its challenge setup for a personal best.
3. **Move one piece and try it again.** Rotate the rail between runs and offer a challenge that uses the changed exit. Compare personal bests within the same setup. Future challenge sets can ask for a particular approach, direction, manual or exit, with optional replay to understand what worked.

Example session. You ollie across the tape, then learn to flick without adding unwanted yaw. Your first rail attempt clips the rear wheel and rolls away sideways with a metallic click. On the retry you delay the pop and land both trucks. You ride out and bank a clean line. Then you move the rail to the diagonal mark, where the same exit now points at the waxed ledge.

## First playable and what earns expansion

Build a board physics test first, then the playable bench with one movable rail, practice, fast retry and one challenge. Keep board customization, replay sharing, larger parks and freeform assembly for after the bench has proven itself.

- **Scale.** Show a gameplay frame without the title to fresh viewers. Ask what is being skated and what it is sitting on. They should describe a fingerboard or miniature board on a real tabletop.
- **Control.** Ask players to call a straight ollie, kickflip, and grind before doing them. Observe repeated attempts, then ask them to describe one miss and recover on the next try. Keep gesture traces, contacts, and outcomes together.
- **Level design.** Compare the straight and angled rail using the same board tune. Watch for two distinct intentional approaches or exits. If the angled rail just increases misses, revisit the layout, camera or affordance.
- **Mobile.** On landscape iPhone Safari and Android Chrome, check thumb occlusion, safe areas, interrupted touches, camera readability, tap-to-control retry time and frame pacing. Aim for a 60 fps frame budget on representative phones and a retry ready within one second. These are targets for playtesting.

The [project brief](project-brief.md) records the technical and brand constraints. The [physics prototype](tasks/physics-spike.md) and [first session](tasks/first-session.md) own implementation and acceptance.

[current control direction](board-line-skate.md)
