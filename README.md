# Spider

An ASCII spider with procedural IK that crawls over every Windows window, drags your cursor along with it, and flashes red-green-blue. One file, one double-click.

Prank virus. No network, no file tampering, no data theft. It just gets in the way.

```
        /\   /\   /\
       /  \_/  \_/  \
      (  @ @ @ @ @ @  )
       \_  ^   ^   ^ _/
         \/  \/ \/  \/
```

## What it does

- 8-legged arachnid with tapered IK limbs, pedipalps, chelicerae and eight eyes, drawn straight onto the desktop. No window frame, no taskbar icon, always on top, clicks pass through.
- Drags the cursor constantly, running between random screen points with the cursor pinned in front of it.
- Flashes red -> green -> blue, forever.
- Glitch trails, step scars, stereo footsteps, sub-bass on grab.
- Hard to kill: `Ctrl+Shift+Q` only kills the process, the wrapper respawns it in a second. Registers itself under `HKCU\...\Run`.
- No on-screen hints at all.

## Quick start

Download `START.vbs` and double-click it.

```powershell
irm https://raw.githubusercontent.com/USER/REPO/main/Crimson.vbs -OutFile "$env:TEMP\Crimson.vbs"
wscript "$env:TEMP\Crimson.vbs"
```

First run installs Python 3.12 if missing, creates a venv, pulls `pygame` and `numpy`, adds itself to autostart and launches. Later runs are instant.

## Hotkeys

| Combo | Action |
|---|---|
| `Ctrl+Shift+P` | Pause / resume (cursor is free while paused) |
| `Ctrl+Shift+T` | Toggle flashing |
| `Ctrl+Shift+M` | Toggle audio |
| `Ctrl+Shift+Up` / `Down` | Spider scale |
| `Ctrl+Shift+Q` | Kill process (auto-restarts) |
| `Ctrl+Shift+X` | **Full quit** |

## Uninstall

`Ctrl+Shift+X`, then delete the `CrimsonSpider` and `CrimsonSpiderBat` values under `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` and remove `%LOCALAPPDATA%\Microsoft\CrimsonSpider`.

## Notes

- Windows 10/11 only. Everything sits on `user32`/`gdi32`.
- SmartScreen may complain about a downloaded `.vbs`: right-click, Properties, Unblock.
- Admin rights not needed. Everything lives in `HKCU` and `%LOCALAPPDATA%`.

## WARNING! THIS FILE WAS CREATED SOLELY FOR INFORMATIONAL PURPOSES AND IS NOT INTENDED TO CAUSE HARM TO PEOPLE'S COMPUTERS. HAVE FUN

## License

MIT.
