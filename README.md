# Tattoo Overwrite
 
![Two lines at the bottom right name the tattoos you would lose, with their icons above](screenshot.png)
 
Ever bought a tattoo and noticed later that another one was gone? The game removes old tattoos without telling you, sometimes even when the two don't touch. Tattoo Overwrite shows which ones you would lose, before you pay.
 
## What it does
- Shows `REMOVES <TATTOO>` at the bottom right while you look at a new tattoo, one line for each tattoo you would lose
- Adds `OBTAINED FROM <PARLOR>` for tattoos that only certain parlors sell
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
Without icons you get the text only. The icons are the game's art, so they are not included, but you can make them from your own copy of the game.
 
There are no finished icons to copy out. The game builds each shop tile from pieces: `shop_swatches.zmt` in `data.rpf` says which background, print and ink colors belong to a tattoo, and the prints are in the texture stores (`.ttpf` files) in the `data` and `pack` folders. The small program in `icon_maker` puts them together the same way. It only reads your game files, uses no internet and comes as source code, so you can check what it does.
 
### From your game files
1. Close the game.
2. Install [Go](https://go.dev/dl/) 1.21 or newer (free).
3. On this page click **Code**, then **Download ZIP**, and unpack it.
4. Open the `icon_maker` folder, right-click an empty spot and choose **Open in Terminal**.
5. Run this with your own two folders, the one of the game and the `scripts` folder of VISE:
 
```
go run . -game "C:\path\to\the\game" -out "C:\path\to\scripts\tattoo_icons"
```
 
You get two folders: `tattoo_icons` in color and `tattoo_icons_bw` in black and white. The mod finds them by itself. A few tattoos can't be found and show no icon. Please don't share the icons.
 
### By hand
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
- I made this for myself and won't work on it any further, so there is no support.
- An update of the game can break it.
- The licence is GPL-3.0: you can change it and share your own version under the same licence.
- The code was written with Claude, an AI by Anthropic.
 
Credits: Nosee Ink (GPL-3.0), Kerosene, VISE and vicerpf (MIT). Not affiliated with the makers of the game.
 
portwatch-verify-x7wjemkergwi
