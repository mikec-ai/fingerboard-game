---
type: Design Decision
title: 'One movement, thirty keepers'
generated:
  by: openai/codex
  at: '2026-12-13T03:00:45.361Z'
superbee_updated_by: openai/codex
---
# One movement, thirty keepers

Pick a person, then find the part they care for. Pick a part and find the people who depend on it. The title names the trade, the task names an action, and one short sentence explains what the player can watch for in the mechanism. Alma winds the mainspring. Otto protects the pivots from friction. Emil adjusts the stones that release the escape wheel. Clara checks that the hands meet at noon. Rosa makes sure the hammer clears the bell so the rim can vibrate.

| Part | Keepers | What to look for |
| --- | --- | --- |
| Mainspring | Alma, Pietro, Greta, Leni, Bruno and Hugo | Winding wheel, steel ribbon and hook |
| Gears | Otto, Marta, Nico, Jan, Anna and Felix | Teeth passing between neighbouring teeth |
| Balance | Emil, Ida, Berta, Elsa, Alois and Ada | Coils opening and closing, pallets alternating |
| Dial | Clara, Flora, Ines, Luc, Lina and Dora | Minute divisions, enamel and the two hands |
| Chime | Rosa, Max, Franz, Theo, Vera and Jakob | Strike, rebound and agreement with the hour |

## Extending the roster

Edit the five groups in `src/watch/world/duties.ts`. Hourvale looks up people by name so changing a route or schedule preserves the assignment. Each inner watch assigns the first five residents one department each. Extras choose different trades at the same benches. A small hash of the name gives consistent trade choices when returning to a watch.

A duty describes responsibility. The street schedule still determines where someone is and whether they are walking, working or asleep. Show the keeper’s actual state while they are away from the bench. The tool field selects the prop, grip and gesture in both levels of detail. A shared shift check stows tools on breaks. Once at work the winding crew supplies turns to the barrel and the other teams reduce the loss rate. See [measurements](review.md) for a week of unattended winding.

Run `node --experimental-strip-types --test test/watch-duties.test.ts`. The tests cover all thirty named roles, the five part links, and the first 245 inner watches with 1,807 residents. Test each link on a phone with help closed and check whether the visible work explains the connection.

[Hourvale](project.md) · [The movement](gear.md) · [Village schedules](society.md) · [Inner watches](worlds.md)
