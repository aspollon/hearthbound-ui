# Hearthbound UI

A cozy user interface for the Conquest of Azeroth client, carved in wood and brass: login screen, character
selection and creation, and the in-game interface.

This is the first version. It will grow piece by piece, and ideas and feedback are very welcome on the
Discord.

**Completely optional.** None of the AFK Realm modules needs it, and it changes nothing on the server. Without
it, everyone simply plays with the normal CoA interface.

## What it changes

- **Login, character selection and creation** (`Data/patch-HB.MPQ`): the Hearthbound login screen, a roster with
  round race portraits, a name banner and warm-toned creation screens. Needs CoA64.exe, which loads
  `Interface\GlueXML\Hearthbound.toc`.
- **Windows and buttons** (`Data/patch-HBU.MPQ`): wood and brass for frames, buttons, tabs, slots, the
  character window, the spell book, the social and quest windows.
- **In-game interface** (`AddOns/HearthboundUI`): player, target, party and target-of-target frames, action bar with
  menu symbols, bag bar and experience rail, cast bar, buffs, tooltips, bags, loot, quest, merchant and dialog windows,
  chat and minimap with its buttons, a calendar on the wooden board, dialogs that open in the middle of the screen,
  and a night look (moon button beside the zone name, or `/hb night` and `/hb day`).
- **Loading screens** (`Data/patch-ZZZZZZZZZ-HBL.MPQ`): 60 hand-painted camp scenes with the Hearthbound sign. Each
  continent draws at random from its own 16 (snow and ice for Northrend, fire and floating isles for Outland, and so
  on); dungeons and every other map share a mixed set. They take the place of CoA's own random loading screens.

All four belong together and are switched on and off together.

## Installing

**With AFK Realm:** turn on *Hearthbound UI* under Add-ons. Players then find a *Hearthbound UI* switch in the
AFK Client launcher (off by default).

**By hand:** copy into your game folder:

| From this repository | To your game folder |
|---|---|
| `Data/patch-HB.MPQ` | `Data\patch-HB.MPQ` |
| `Data/patch-HBU.MPQ` | `Data\patch-HBU.MPQ` **and** `Data\enUS\patch-enUS-Z.MPQ` (the same file twice: the locale copy is the one that wins over CoA's own locale patches) |
| `Data/patch-ZZZZZZZZZ-HBL.MPQ` | `Data\patch-ZZZZZZZZZ-HBL.MPQ` |
| `AddOns/HearthboundUI` | `Interface\AddOns\HearthboundUI` |

Then delete the game's `Cache` folder and start the game.

**Removing:** delete those files again, delete `Cache`, start the game.

## In the repository

- `tools/loadscreens/`: puts the sign on the wallpapers (`make.py`), builds the loading-screen BLPs and the
  `LoadingScreens.dbc` / `LoadingScreenVariation.dbc` pools (`build.py`, pools in `pools.py`) and packs the MPQ.
- `glue/`: the Lua of the login and character screens (also inside `patch-HB.MPQ`).
- `kit/part3/`: chat tabs, chat board with input strip, minimap ring and action board (replacing the first kit's).
- `kit/part2/`: close button, check box, scroll bar, slider, drop-down, nameplate rail, window tabs, stepper.
- `kit/part1/`: the cut-out pieces of the second kit sheet set (menu symbols, minimap buttons, bag, loot, quest,
  merchant and dialog windows, tooltip, cast bar, experience bar, party and target-of-target frames, aura frames).
- `tools/`: the Python scripts that build the textures and both archives from the Hearthbound UI kit and the
  client's own files.

## Credits and license

The look follows the character screens of EsteriaWoW. The code is AGPL-3.0 (see `LICENSE`). Textures recoloured
from the game client remain the property of Blizzard Entertainment.
