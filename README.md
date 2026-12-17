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
  chat and minimap with its buttons.

All three belong together and are switched on and off together.

## Installing

**With AFK Realm:** turn on *Hearthbound UI* under Add-ons. Players then find a *Hearthbound UI* switch in the
AFK Client launcher (off by default).

**By hand:** copy into your game folder:

| From this repository | To your game folder |
|---|---|
| `Data/patch-HB.MPQ` | `Data\patch-HB.MPQ` |
| `Data/patch-HBU.MPQ` | `Data\patch-HBU.MPQ` **and** `Data\enUS\patch-enUS-Z.MPQ` (the same file twice: the locale copy is the one that wins over CoA's own locale patches) |
| `AddOns/HearthboundUI` | `Interface\AddOns\HearthboundUI` |

Then delete the game's `Cache` folder and start the game.

**Removing:** delete those files again, delete `Cache`, start the game.

## In the repository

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
