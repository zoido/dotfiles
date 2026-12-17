# Kanshi display modes

Kanshi changes the display layout when you connect or disconnect a display. A profile is a set of display settings that kanshi applies together. Kanshi runs on every computer.

Chezmoi manages `~/.config/kanshi/config`. That file only includes `~/.config/kanshi/local`. Chezmoi creates `local` once and does not change it after that. Put the profiles for each computer in `local`.

## Display modes

To change the mode, press `Mod+P` and select a mode in the menu. The menu runs `kanshictl switch <profile>`, so `local` must have profiles with these names:

| Profile | Displays |
| --- | --- |
| `primary` | Only the primary displays are on. |
| `secondary` | Only the secondary display is on. |
| `both` | The primary displays and the secondary display are all on. |

The primary displays are the displays that you use every day at this computer. The secondary display is a display that you connect for a short time, for example a TV or a projector.

When a display connects, kanshi uses the first profile that matches all connected displays. `primary` comes first, so a secondary display stays off until you select another mode. To change the default, move a different profile to the top.

## One primary display

Chezmoi creates `local` with profiles for one primary display. The `$primary` alias names that display. The default alias is `eDP-1`. To use a different display, change the alias. To see the output names, run `niri msg outputs`.

The secondary display is `*`, which matches any one other output. An unnamed profile at the end turns on the primary display when it is the only connected display.

## Two primary displays

For two primary displays, give each display an alias and name both of them in each profile. This example has two monitors next to each other:

```text
output "Dell Inc. DELL U2723QE ABC123" alias $left
output "Dell Inc. DELL U2723QE DEF456" alias $right

profile primary {
    output $left enable position 0,0
    output $right enable position 2560,0
    output * disable
}

profile both {
    output $left enable position 0,0
    output $right enable position 2560,0
    output * enable
}

profile secondary {
    output $left disable
    output $right disable
    output * enable
}

profile {
    output $left enable position 0,0
    output $right enable position 2560,0
}
```

To read the manufacturer, model, and serial number of a display, run `niri msg outputs`.

After you change a file, run `kanshictl reload`.
