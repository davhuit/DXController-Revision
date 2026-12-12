# DXController-Revision
Gamepad support for Deus Ex: Revision. Port of [DXController](https://github.com/dsgls/DXController)

> **Work in progress.** Current state: the gamepad backend of DXController (SDL3: analog
> sticks, deadzones, response curves, button/axis remapping) runs inside Revision. The
> script-side features of the mod (weapon wheel, on-screen keyboard, menu navigation,
> controller settings screen) are not ported yet.

## Why a port is needed

DXController ships its gamepad backend inside a custom `DeusEx.exe` launcher. Revision
runs on its own closed-source `Revision.exe`, which cannot be replaced.

This port moves the backend into a **native package DLL** (`DXCRev.dll`). Unreal Engine 1
loads a package DLL by itself as soon as an ini line names one of its classes, so no
launcher is needed: the DLL provides `DXCRev.PadInput`, a subclass of Revision's input
handler (`Extension.InputExt`), selected with one ini line.

## Installation

1. Copy `DXCRev.dll` and `SDL3.dll` into `Deus Ex\Revision\System\`.
2. In `Deus Ex\Revision\System\Revision.ini` (and `RevisionDefault.ini`), section
   `[Engine.Engine]`, replace
   ```
   Input=Extension.InputExt
   ```
   with
   ```
   Input=DXCRev.PadInput
   ```
3. In Steam, disable Steam Input for Deus Ex (Properties → Controller), otherwise Steam
   translates the pad to keyboard/mouse on top of the mod.

To uninstall, put `Input=Extension.InputExt` back.

## Default controls (same as DXController)

| Pad | Action |
|---|---|
| Left stick | Move |
| Right stick | Look |
| A / B / X / Y | Jump / Reload / Use / Switch ammo |
| RB | Fire (temporary, until the script part handles the triggers) |
| Back / Start | Inventory (temporary; player menu once the script part is ported) / Main menu |
| D-pad | Belt slots 1-4 |

Stick and button tuning uses the same ini sections as DXController
(`[DXController.ControllerSettings]`, `[DXController.GamepadButtonMap]`,
`[DXController.GamepadAxisMap]`).

## Building

`Native/build.sh` cross-compiles the DLL from Linux with clang + lld-link (no Visual
Studio needed). It needs `clang`, `lld`, `llvm-dlltool` and the mingw-w64 import
libraries (`mingw-w64-i686-dev` on Debian/Ubuntu); SDL3 is downloaded by
`Native/fetch-sdl3.sh`. `Native/compat/` holds the minimal C/C++ runtime headers used by
that cross build.

`Native/check-imports.py build/DXCRev.dll <Revision\System>` checks that every function
the DLL imports exists in the game's DLLs.

## Licence

GPLv3, like DXController. The Unreal Engine 1 / Deus Ex SDK headers under `Native/sdk/`
come from the DXController repository (with small fixes so that clang accepts them).
