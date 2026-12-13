---
type: Design Decision
title: 'Hourvale working clothes, grips and planted steps'
generated:
  by: openai/codex
  at: '2026-12-13T14:57:52.423Z'
superbee_updated_by: openai/codex
---
# Trade uniforms and articulated hands

[The keepers of Hourvale](keepers.md) supersedes the old everyday wardrobe. The proportions and grip tests still apply.

## One workshop, five trades

Every keeper now wears the jewel setter’s brass, wool and leather. The spring shop wears deep petrol, the gears shop oxblood, the balance shop blue, the dial shop ivory and the chime shop plum. Assignment comes from the actual work roster, including the smaller watches. The two figures in the reunion and the station traveller share the same wardrobe. A winding key protrudes from the back, a fob sits above the belt and articulated fingers curl around the tool grip. A closer view reveals the winding crown and etched lens. Keepers at both distances retain their two loupes, articulated forearms and the winding key.

The coat, boots, brass hinges and mask share one skinned mesh and shader. The setter and street cast import the same base pigments. The 64 KiB fabric swatch also stores brushed metal. The lens lights need no extra point lights. Removing the old eyelid morph saves eight bytes per vertex.

The first complete crowd crossed 61,000 triangles. Removing internal end caps and simplifying distant surfaces brought all thirty uniforms and their ten kinds of tools to 53,266 triangles in one street draw. A close figure including its tool ranges from 12,600 to 14,928 triangles. A new regression uses all five trades, counts each lens and checks the 60,000 triangle ceiling with tools attached. The character, workshop, movement, duty and spacing suites passed 27 checks. A Chromium studio pass compared full poses, work, backs and distant versions. These counts describe the figures alone. They cannot establish phone frame rate.

## Earlier design record

### A walk should read from the boots up

At 16:00 Alma should be visibly handling the winding wheel before the player reads her assignment. Put both hands on the brass rim, bring her eyes to the teeth as she turns the wheel, and keep her feet planted. The [resident system](people.md) and [daily errands](society.md) supply the identity and activity. The [independent review](critique.md) identified the empty hands as a break in the illusion.

## Clothing and props

- Keep close and distant costumes on one skeleton. The overview omits geometry concealed under skirts and most trim. It still needs a legible profile, hand placement and load.
- Build new outfits on the same torso sections in `people/costumes/bodice.ts`. Use the rib cage and waist to establish fit, then add facings, collar and straps. Marta wears tied linen, Alma a laced bodice and Rosa a shoulder mantle. A small watch or pin can reward close inspection.
- Shape diagonal compression folds near bent elbows. The forearm reaches a continuous wrist, palm and four curved fingers with an opposing thumb. Keep the palm centre aligned with the grip target in `people/work.ts`. Tag dyes with the matching material before cutting each figure.
- The town schedule still uses its original occupation codes. The kit in `people/work.ts` assigns the matching watch part, grip and gesture. The same mesh holds the resident and load. Carrying and lowering use two-segment arm solves. Off-duty actors put their tools away.
- A keeper can turn a spoked winding wheel, tilt an oiler, lower a riveted case, test the hour bell or examine a calibrated dial. The kit also supplies coils, a miniature bell and tuning fork, reference diagrams, a paired hammer case and a pocket watch. Assemble new profiles on the same local origin, then check both grips through the full gesture. The pieces move with the keeper. Individual watch hands and gear teeth do not run a second simulation.

## Movement and checks

Advance the gait by measured travel. During support the ankle target moves back by the distance covered. During swing a cubic curve returns the foot at matching speed. A two-segment leg solve fits those targets while the pelvis rises over the support foot. Shorter steps and a wider lower hem accommodate the skirt. Blend the work gestures from `business.ts` with the still pose when hands are free. Preserve the opening yaw when explicitly authored and turn along the shortest angle thereafter.

An isolated 60 Hz straight walk at 0.28, 0.30 and 0.32 units per second covered 1,440 stance samples for Alma and Pietro. Maximum forward slip was under 0.000121 scene units and vertical deviation under 0.000135. A separate 180-frame sample of 25 keepers at the four o’clock shift checked 9,000 palm placements across the five gestures. The existing four resident tests and TypeScript checks passed. Chromium renders were checked at close range with and without loads.

These checks cover straight travel at normal speed. Turning, starts, crowded corners, time acceleration and physical phone performance need separate review. The figures are stylized procedural miniatures. Inspect sleeve intersections, shoulder seams, thumb placement and hem clearance again after edits to body proportions.
