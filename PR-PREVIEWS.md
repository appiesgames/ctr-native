# CTR Expanded pull request previews

These are proposals for review. The two linked prototypes show the earlier behavior. The renderer investigation has no patch yet.

| Proposal | Current state |
| --- | --- |
| [235 · Management lists](#235-management-lists) | [Fork PR 2](https://github.com/appiesgames/ctr-native/pull/2) needs two corrections |
| [233 · Random character and skin](#233-random-character-and-skin) | [Fork PR 3](https://github.com/appiesgames/ctr-native/pull/3) uses R2. The proposal replaces that interaction |
| [108 · Ground seams](#108-ground-seams) | Reproduced on two tracks. Cause under investigation |

## 235 Management lists

**Proposed title** `feat(custom-content): toggle tracks and characters directly from the list`

### Draft for Bob

Hi Bob, thanks for catching those two cases! I'd like to keep Left and Right as a quick way to toggle the highlighted track or character. One tap changes it once and keeps you on the same row. L2 and R2 still page through the list.

If you press Confirm and a direction together, Confirm wins. You go straight to the details without changing anything. If saving a toggle fails, you'll see the error on the list and the old setting stays in place.

I reproduced both problems in the menu tests on the first version. I'd add regression tests for both lists, including a failed save followed by a successful retry.

### Review checklist

- Give Confirm priority in both lists. Verify that neither Left nor Right triggers a write alongside Confirm.
- Show the localized error on the track list. Check the actual prompt text, sound, unchanged row and state. Clear stale errors on success or exit.
- Check holding a direction, paging, empty lists and the existing detail controls. Run Windows and Linux tests and check the prompts in game.

## 233 Random character and skin

**Proposed title** `feat(character-select): add a ? tile for a random character and skin`

### Draft for Bob

Hi Bob, I'd go with the `?` tile you suggested. Pick it once and you get a character and a skin in one go. If you like picking your own skin, the regular character tiles still work as usual.

I'd roll the character first, then choose from their available looks, including the original. That gives a character with ten skins the same chance as one with none. In multiplayer, two players can get the same character with different looks, but they can't get the exact same one.

I'd put the tile on the main roster only, with the option on in Expanded and off in Vanilla. It would leave the Adventure boss picker alone.

### Decisions for review

- **Confirmation.** One press would advance immediately in solo play. A second confirmation would let solo players reroll. The proposal uses one press.
- **Layout.** Use the scrolling roster when the option is enabled. The fixed grid has no spare cell with eight custom racers. This changes the layout for small rosters too, especially in split screen.
- **Selection.** Keep the last real preview while hovering. Choose an eligible family, then a free look. Resolve a real entry before saving or advancing. Keep the menu roll independent of gameplay randomness.
- **Tests.** Cover locks, disabled entries, an empty pool, the last free skin, simultaneous picks, undo, restored selections and engine choice. Check one to four players on screen. The navigation probe covered 9,855 cases. Actual selection and confirmation still need testing.

## 108 Ground seams

**Working title** `fix(pgxp): keep shared road edges aligned through clipping`

Hold this proposal until the cause is confirmed.

### Evidence for Bob

Thanks for the screenshots, Bob! I could reproduce a thin line across the ground on Mystery Caves and Crash Cove with Perspective and Native scale. In both examples, two polygons agreed on the integer coordinates of an edge but ended up drawing it in slightly different places with PGXP on.

I checked the two edges against the rendered frames at 2560×1440. In the areas I measured, the gap accounted for all 263 yellow pixels on Mystery Caves and all 123 black pixels on Crash Cove. I haven't matched the exact shot on the ice yet.

### What would justify a fix

The measurements came from an instrumented Linux software render based on `11606a6ae7`. They establish where the gaps appeared. The reason the precise coordinates diverged is still open.

- Repeat the Mystery Caves and Crash Cove captures on current upstream with the same camera in Off, Geometry and Perspective modes.
- Trace a shared corner through clip record copying, transformation and precision lookup. Check whether a live position was evicted before changing the cache.
- Require a focused test that fails before the correction and passes afterwards. Compare repeated frames, silhouettes, transparency and Off mode. Verify Blizzard Bluff separately.
