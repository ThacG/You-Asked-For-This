# Office screens

Shop with game passes, leaderboards, invitation, settings, party panel C and the tags at the top of the lobby. The data behind them is described in the [lobby system](../plans/LOBBY_SYSTEM.md).

**Status:** built, compiled, controllers run against fake remotes outside Studio. Not seen in Studio yet, so the built screens have no marks.

| Screen | View in src/lobby/client | Controller | Picture in assets/previews/ui |
| --- | --- | --- | --- |
| Staff shop and passes | ShopView | ShopController | Concept_Shop_A |
| Gift page and the card for a gift that arrived | GiftPage | ShopController | Concept_Shop_A |
| Leaderboards, on the screen and on the monitor | BoardView | BoardController | Concept_Boards_B |
| Invitation | InviteView | InviteController | Concept_Invite_B |
| Settings, also for a run | SettingsView | SettingsController | Concept_Settings_A |
| Party form, waiting crew, invite list, notes | PartyView | PartyController | Concept_Party_C2_Avatars |
| Money and buttons at the top | HudView | ShopController | Concept_Invite_B |

Shared parts: `Kit` (cut paper), `Icons`, `Avatars` (real bodies as stickers), `Obey` (settings that belong to no screen, and the titles over heads).

- **One screen at a time.** The attribute `OfficeScreen` on the own player holds `Shop`, `Boards`, `Settings` or nothing. `Kit.open(name)` changes it.
- **Artwork** comes from `python scripts/art/lobby_parts.py`, which also copies it into Studio. Run it again after a Studio update. Until the pictures are uploaded, players see plain shapes.
- **Controller:** D-pad up shop, right boards, down settings. L1 and R1 change tabs, B closes. An invitation is answered with D-pad right or left, or with X or Y while a screen is open.

## Looking at a screen

In the lobby place, in Edit. Delete `StarterGui.Look` afterwards. Real avatars need Play, in Edit paper dolls stand in.

```lua
local g = Instance.new("ScreenGui"); g.Name = "Look"; g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; g.Parent = game.StarterGui
local L = game.StarterPlayer.StarterPlayerScripts.Lobby
require(L.ShopView).example(g, "Gear")
```

| Screen | Last line |
| --- | --- |
| Shop | `require(L.ShopView).example(g, "Gear")`, also `"Supplies", "Biscuit"`, `"Capsule"`, `"Style", "TrailRainbow"` |
| Shop, refused | `require(L.ShopView).example(g, "Style", "DeepEnd", "Locked")` |
| Passes | `require(L.ShopView).example(g, "Passes", "CrewCoffee")` |
| Gift page | `require(L.ShopView).example(g, "Passes", "NightShift", nil, "Chosen")`, also `Loading`, `List`, `Alone`, `NoList`, `Finding`, `Found`, `FoundHas`, `NotFound`, `Paid`, `Shut`, `Sending`, `Window`, `Way`, `Sent`, `Refused`, `Kept` |
| Gift card | `require(L.GiftPage).exampleCard(g, "Gift")` |
| Boards | `require(L.BoardView).example(g, "Depth")`, `(g, "Money", "Friends")`, `(g, "Depth", "Friends", "Empty")` |
| Monitor | `require(L.BoardView).exampleWorld(part)` with the part tagged `CrewScreen`, then delete its `Boards` |
| Invitation | `require(L.InviteView).example(g)`, over: `(g, "Full")` |
| Settings | `require(L.SettingsView).example(g, "Sound")`, also `Picture`, `Comfort`, `Controls`, `Players` |
| Party | `require(L.PartyView).example(g, "form")`, also `party`, `guest`, `moving`, `invite`, `notice` |
| Tags | `require(L.HudView).example(g)` |
