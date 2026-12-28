# Tattoo Overwrite

![Two lines at the bottom right name the tattoos you would lose, with their icons above](screenshot.png)

Ever bought a tattoo and noticed later that another one was gone? The game removes old tattoos without telling you, sometimes even when the two don't touch. Tattoo Overwrite shows which ones you would lose, before you pay.

## What it does
- Shows `REMOVES <TATTOO>` at the bottom right while you look at a new tattoo, one line for each tattoo you would lose
- Adds `OBTAINED FROM <PARLOR>` for tattoos that only certain parlors sell
- Uses the game's own font
- Optional black and white icons of the tattoos you would lose
- Only reads what your character wears. It changes nothing in the game or your save, and it doesn't block a purchase

## What you need
- Game build 1.0.2.1, story mode
- [VISE](https://github.com/letilav0/VISE). Tested with VISE 1.2.0 and the Vodka launcher only

## Install
1. Close the game.
2. Copy `scripts/tattoo_overwrite.luau` into the `scripts` folder of VISE (with Vodka: the `scripts` folder of Vodka).
3. Start the game and look at tattoos in any parlor.

## Icons (optional)
The icons are the game's art, so they are not included. Without them you get the text only. To make your own:
1. Make a folder `tattoo_icons` inside the `scripts` folder.
2. Put in a square PNG for each tattoo you want, for example a cropped screenshot of its shop tile.
3. Name it after the tattoo: small letters, `_` for spaces, no apostrophes or dots. "Deathly Weapons" becomes `deathly_weapons.png`.
4. For black and white, make the pictures gray yourself. The mod shows them as they are.

If two tattoos have the same name, use the ID from `tattoo_names.txt` instead, for example `2F55FE3E.png`.

## Settings
Open `tattoo_overwrite.luau` in a text editor. Near the top:
- `COLORS`: true for text in the game's menu colors, false for white
- `DARKER`: how much darker the icons are, in percent
- `DROP_SHADOW`, `INNER_SHADOW`: 0 none, 1 fine, 2 strong

## Remove
Delete `tattoo_overwrite.luau` and `tattoo_icons` from the `scripts` folder.

## Good to know
- I made this for myself and won't work on it any further, so there is no support.
- An update of the game can break it.
- The licence is GPL-3.0: you can change it and share your own version under the same licence.
- The code was written with Claude, an AI by Anthropic.

Credits: Nosee Ink (GPL-3.0), Kerosene and VISE (MIT). Not affiliated with the makers of the game.

portwatch-verify-x7wjemkergwi
