# Development notes

Working notes for porting DXController to Deus Ex: Revision. Read this first.

## Constraints

- `Revision.exe` is closed source and owns the main loop (it also hosts a native class,
  `RevisionInternal.LaunchSystem`), so DXController's launcher cannot be used.
- Revision ships its script packages **without source text** (`ucc batchexport` gives 0
  classes for `Revision.u`, `RF.u`, `RevisionUI.u`, and only 9 for its `DeusEx.u`).
  Consequence: Revision's `DeusEx.u` cannot be rebuilt, so DXController's overlay edits
  to `DeusEx.u` must move into our own subclasses.
  Decompiled sources (UE Explorer) are kept locally as a reference only, never committed.
- Revision's `DeusEx.dll` and `WinDrv.dll` are identical to the GOG/Steam ones; its
  `Core.dll` is a patched build (same exports for what we use). Viewport manager is
  `WinDrvLite.WindowsClientLite`.

## Native side (done): `DXCRev.dll`

Native-only package (no `.u` yet), loaded by the engine because `Revision.ini`
`[Engine.Engine]` says `Input=DXCRev.PadInput`. `UPadInput` subclasses `XInputExt`:

- Runs DXController's `CGamepad` (SDL3) unchanged.
- Polls **outside the level tick**: `ReadInput` posts a message to the game window, the
  subclassed window proc polls when the message pump dispatches it. Injecting input events
  inside the level tick crashed Revision's UI (`XRootWindow::InitializeWindows`,
  `initCount == 0`).
- Sends `IST_Hold` for held pad buttons (WinDrv only does it for real keyboard keys), from
  the message pump like the rest (sending it inside the level tick was suspected of a
  `TickAllActors` crash after Revision's mission-start save),
  unless it detects the viewport already does.
- No pad events during a save/load or right after it (LevelAction != None, or a frame
  longer than 0.15 s, blocks the pad for 0.5 s): spamming jump during Revision's
  mission-start autosave (which reloads the level) crashed `TickAllActors`.
- Applies DXController's pad bindings in memory, and re-applies them every frame:
  Revision reloads its own `[Extension.InputExt]` pad bindings on level change.
- Temporary menu navigation until the script part exists: D-pad / A / B / Start are first
  offered to the root window as arrows / Space / Escape.
- Implements the launcher's console commands (`GamepadReload`, `GamepadSampleCurve`,
  `GamepadGetRawMag`, `GamepadGetInfo`) in `Exec`.

Cross build quirk: in `compat/stl`, placement new must cast to `void*`, otherwise for
`wchar_t` (= `TCHAR` with `/Zc:wchar_t-`) Unreal's `operator new(size_t, const TCHAR*)`
is picked and allocates instead of constructing.

## Script side (to do): `DXCRev.u`

Revision's class chain (from the decompiled reference):

| Role | Stock DX | Revision |
|---|---|---|
| Console | `Engine.Console` | `RF.RFConsole` -> `Revision.RevConsole` (native) |
| Root window | `DeusEx.DeusExRootWindow` | `RF.RFRootWindow` -> `Revision.RevRootWindow` |
| Player | `DeusEx.Human` | `RF.RFPlayer` -> `Revision.RevJCDentonMale` |

Plan:
1. `ControllerConsole extends Revision.RevConsole` (`Console=` in `Revision.ini`).
2. DXController's `DeusExPlayer` / `Human` additions -> a subclass of `RevJCDentonMale`
   (check saves and the `[DefaultPlayer]` class first).
3. `ControllerRootWindow extends Revision.RevRootWindow`. `RFRootWindow` has an
   `event MutateNewChild(Window NewParent, out class<Window> DesignatedClass)` hook that
   Revision uses to swap stock menu classes for its own: use it to attach the mod's menu
   navigation without touching `DeusEx.u`.
4. Weapon wheel, on-screen keyboard, controller settings, then per-screen menu navigation.

Script compile: done by the user on Windows (`UCC.exe` + `Editor.dll` copied into
`Revision\System`, `.bat` files there), Claude reads `UCC.log`.
