This is a shader for Windows Terminal that mimics a retro CRT terminal with glow, grain and vignette. 

![Retro CRT terminal shader](Screenshot.png)

The font used is [Glass TTY VT220](https://github.com/svofski/glasstty) (public domain), and its letters contain scanline stripes.

Instructions for implementing it: 

1. Right-click `Glass_TTY_VT220.ttf`, choose **Install for all users**, then restart Windows Terminal.
2. Save `vt220-green.hlsl` somewhere permanent, such as `C:\Users\<you>\wt\`.
3. Open `settings.json` (Ctrl+Shift+,) and merge this into your existing `schemes`:

```json
"schemes": [
    {
        "name": "VT220 Green",
        "background": "#010704", "foreground": "#8FF2AB",
        "cursorColor": "#8FF2AB", "selectionBackground": "#2F6B42",
        "black": "#010704", "red": "#6FBF85", "green": "#7FD998", "yellow": "#A8FFC2",
        "blue": "#5CA872", "purple": "#74C58B", "cyan": "#8BE8A4", "white": "#8FF2AB",
        "brightBlack": "#3F7A52", "brightRed": "#98FFB5", "brightGreen": "#A0FFBB", "brightYellow": "#C8FFD8",
        "brightBlue": "#7BD693", "brightPurple": "#90F0AA", "brightCyan": "#B4FFCA", "brightWhite": "#D8FFE4"
    }
],
```

**Font size matters.** The stripes are evenest at size 15 with 100%, 150% or 200% display scaling. At 125%, use 18.

**Tuning:** the settings are at the top of the `.hlsl` file. Lower `GLOW_FAR` and `GLOW_CEILING` if it's too hazy for long sessions. Amber values are in the comments, though you'd also want an amber color scheme.

**Color:** everything turns green, including `ls` colors and syntax highlighting, which show up as different brightness levels. To limit the look to one shell, put the settings in that profile instead of `defaults`.

Add a profile in the list of the profiles (or in the `defaults` section under profiles) in the `settings.json` file:

```json
{
    "guid": "{75dbe9c1-bd8b-439c-987d-953b9683f35e}",
    "name": "Retro Command Prompt",
    "commandline": "%SystemRoot%\\System32\\cmd.exe",
    "startingDirectory": "%USERPROFILE%",
    "colorScheme": "VT220 Green",
    "font": { "face": "Glass TTY VT220, Cascadia Mono", "size": 15 },
    "antialiasingMode": "aliased",
    "intenseTextStyle": "bright",
    "cursorShape": "filledBox",
    "padding": "8",
    "experimental.pixelShaderPath": "C:\\Users\\<you>\\wt\\vt220-green.hlsl"
}
```
