# Patch notes

## 0.9.1 (2026-12-31)

### Scans less
The mod used to read your tattoos every 0.4 seconds, wherever you were. Now it depends on what you are doing:

| Situation | Reads your tattoos |
|---|---|
| A character has loaded, or you switched | right away, until the look stays the same (about 3 seconds) |
| At a tattoo parlor | every 0.4 seconds, so the warning still shows up before you pay |
| Anywhere else | every 10 seconds |

### Knows both main characters
- At a parlor it also reads the tattoos of the other main character when they are close by. You get the right warning when they take the seat instead of you.
- What it knows about both characters is kept through the cutscene of the seat. A loading screen still clears it.

### Fixed
- A wrong warning at a parlor when a tattoo had been changed somewhere else before.

### Tested
Warnings at parlors and the other character taking the seat both work in the game. The setup is in the [README](README.md#compatibility).

## 0.8.5 (2026-12-28)
First public version.
