# Tattoo Overwrite
 
![Two lines at the bottom right name the tattoos you would lose, with their icons above](screenshot.png)
 
Ever bought a tattoo and noticed later that another one was gone? The game removes old tattoos without telling you, sometimes even when the two don't touch. Tattoo Overwrite shows which ones you would lose, before you pay.
 
## What it does
- Shows `REMOVES <TATTOO>` at the bottom right while you look at a new tattoo, one line for each tattoo you would lose
- Adds `OBTAINED FROM <PARLOR>` for tattoos that only certain parlors sell
- Optional black and white icons of the tattoos you would lose
- Looks closely only at tattoo parlors and after a character has loaded, elsewhere just every 10 seconds
- Only reads what your character wears. It changes nothing in the game or your save, and it doesn't block a purchase
 
## What you need
- Game build 1.0.2.1, story mode
- [VISE](https://github.com/letilav0/VISE)

What changed in each version is in the [patch notes](CHANGELOG.md).

## Compatibility
| Mod | Game | VISE | Launcher | System | Result |
|---|---|---|---|---|---|
| 0.9.1 | 1.0.2.1 | 1.2.0 | Vodka 1.1.5 | Windows 11 | Loads and reads tattoos. Warnings at parlors and the other character taking the seat are not confirmed yet |

Does it work on another system, launcher or version? Please [open an issue](https://github.com/stefvn-sys/tattoo-overwrite/issues) with these details and it gets added here.
 
## Install
1. Close the game.
2. Copy `scripts/tattoo_overwrite.luau` into the `scripts` folder of VISE (with Vodka: the `scripts` folder of Vodka).
3. Start the game and look at tattoos in any parlor.
 
## Icons (optional)
Without icons you get the text only. The icons are the game's art, so they are not included, but you can make them yourself.

Make a folder `tattoo_icons` inside the `scripts` folder and put in a square PNG for each tattoo, for example a cropped screenshot of its shop tile. Name it after the tattoo: small letters, `_` for spaces, no apostrophes or dots. "Deathly Weapons" becomes `deathly_weapons.png`. If two tattoos have the same name, use the ID from `tattoo_names.txt`, for example `2F55FE3E.png`.

## Settings
Open `tattoo_overwrite.luau` in a text editor. Near the top:
- `COLORS`: true for text in the game's menu colors, false for white
- `BLACK_AND_WHITE`: true for black and white icons, false for color
- `DARKER`: how much darker the icons are, in percent
- `DROP_SHADOW`, `INNER_SHADOW`: 0 none, 1 fine, 2 strong
 
## Remove
Delete `tattoo_overwrite.luau`, `tattoo_icons` and `tattoo_icons_bw` from the `scripts` folder.
 
## Good to know
- I made this for myself, but problems that are found get fixed in updates, made with Claude. Please [open an issue](https://github.com/stefvn-sys/tattoo-overwrite/issues), say what happened, and add the lines with `tattoo_overwrite` from `vise.log`. There is no promise of when.
- An update of the game can break it.
- The licence is GPL-3.0: you can change it and share your own version under the same licence.
- The code is written and updated with Claude, an AI by Anthropic.
 
Credits: Nosee Ink (GPL-3.0), Kerosene, VISE and vicerpf (MIT). Not affiliated with the makers of the game.
 
portwatch-verify-x7wjemkergwi
