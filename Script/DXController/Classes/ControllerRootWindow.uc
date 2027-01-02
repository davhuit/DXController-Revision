//=============================================================================
// ControllerRootWindow — DeusExRootWindow subclass.
//
// Owns gamepad navigation when a menu is on top:
//   IK_Joy5 (LB)   -> previous persona tab
//   IK_Joy6 (RB)   -> next persona tab
//   IK_Joy7 (Back) -> close the menu (delegates to pawn TogglePlayerMenuWindow)
//
// The menu open/close logic, LastPersonaScreen memory, and persona-stack
// traversal all live on DeusExPlayer. This class just routes UI-time
// events; the pawn's exec handles binding-time events when no menu is
// open. Both paths land on the same pawn method.
//
// Engine-routed via [Engine.Engine] Root=DXController.ControllerRootWindow
// in DeusEx.ini.
//=============================================================================
class ControllerRootWindow extends RevRootWindow;

// Deus Ex: Revision port: Root=DXController.ControllerRootWindow in Revision.ini.
// The DeusExRootWindow hooks the mod added (CloseGamepadKeyboard, GamepadNavLog,
// GamepadDebugLog, IsGamepadCursorMode, PreTravelNotify) are plain functions
// here, and the gamepad state the mod kept on DeusExPlayer is on ControllerConsole.


// Persona screen tab order, matching the vanilla navbar
// (../deusex-scripts/DeusEx/Classes/PersonaNavBarWindow.uc:28-40 with
// buttons created in reverse to render left-to-right).
var Class<PersonaScreenBaseWindow> PersonaScreens[8];
var RadialMenuWindow radial;
var OnScreenKeyboardWindow keyboard;

// Cursor mode.
const CM_Gamepad = 0;
const CM_Mouse   = 1;
var int cursorMode;

// Baseline cursor position captured each time we hide the cursor.
// ShowCursor(False) suppresses MouseMoved dispatch at the script level
// (vanilla uses it in modes where mouse motion isn't expected — see
// MenuScreenCustomizeKeys' "press a key to rebind" mode). To detect
// the user grabbing the mouse, Tick polls GetCursorPos and compares
// against this baseline.
var float lastCursorX, lastCursorY;

// Focus overlay (drawn above all menu content when in CM_Gamepad).
var MenuFocusOverlay focusOverlay;

// Button-legend overlay (drawn above all menu content when in CM_Gamepad).
var ControllerHintOverlay hintOverlay;
var int scopeZoomLevel;     // 1 weakest .. 3 strongest, see SyncScopeZoom

// Periodic autosave: a non-window manager (polled from Tick) plus a
// read-only bottom-left notice overlay. See AutoSaveManager.
var AutoSaveManager autoSave;
var AutoSaveToastWindow autoSaveToast;

// Nav controller registry. Keyed by screen class via parallel arrays.
// Entries populated in InitWindow. Concrete classes are instantiated
// lazily on first attach.
// Size 64 (Revision port: 48 was too small once Revision's own screens
// were added). RegisterNav
// silently drops any call past ArrayCount, so this MUST stay >= the
// number of RegisterNav calls in RegisterNavControllers.
var Class<MenuNavController> navClasses[64];
var Class<Window>            navScreenKeys[64];
var MenuNavController        navInstances[64];
var int                      navCount;

// Active nav controller (the one whose screen is currently on top).
var MenuNavController activeNav;

// Diagnostic: last reported top-screen class name from Tick, used to
// emit a log line only on transitions (avoid per-frame spam).
var string lastDiagTopName;
var localized string MapsTitle, MapsText;        // see KeepFirstMaps
var transient bool bMapsRestart;
var transient PersonaScreenBaseWindow titledScreen;   // see TranslateScreenTitles

// Diagnostic: millisecond-of-day sampled at the previous Tick, for the
// wall-clock frame-spike detector in Tick. LevelInfo's wall-clock fields
// are used rather than Level.TimeSeconds because the UI pause freezes
// game time during the very menu-open stall we want to measure, and they
// aren't subject to the engine's DeltaTime clamp. 0 = no sample yet.
var int lastTickClockMs;

event InitWindow()
{
    Super.InitWindow();

    radial = RadialMenuWindow(NewChild(Class'RadialMenuWindow'));
    radial.SetWindowAlignments(HALIGN_Full, VALIGN_Full, 0, 0);

    focusOverlay = MenuFocusOverlay(NewChild(Class'MenuFocusOverlay'));
    focusOverlay.SetWindowAlignments(HALIGN_Full, VALIGN_Full, 0, 0);

    hintOverlay = ControllerHintOverlay(NewChild(Class'ControllerHintOverlay'));
    hintOverlay.SetWindowAlignments(HALIGN_Full, VALIGN_Full, 0, 0);

    keyboard = OnScreenKeyboardWindow(NewChild(Class'OnScreenKeyboardWindow'));
    keyboard.SetWindowAlignments(HALIGN_Full, VALIGN_Full, 0, 0);

    autoSave = New(None) Class'AutoSaveManager';
    autoSave.Init(Self);

    autoSaveToast = AutoSaveToastWindow(NewChild(Class'AutoSaveToastWindow'));
    autoSaveToast.SetWindowAlignments(HALIGN_Full, VALIGN_Full, 0, 0);

    RegisterNavControllers();
    Class'ControllerSettings'.static.Repair(parentPawn);
    cursorMode = CM_Gamepad;

    // Unconditional, once per root creation: proof in a user's ticket log
    // that the Root= override took effect and the nav registry populated.
    Log("DXC-NAV ROOT-INIT class=" $ string(Class)
        $ " navCount=" $ string(navCount));
}

// Revision forces the UI Scaling to 1x in the intro (RFRootWindow.ResizeRoot): on a high
// resolution, its subtitles are tiny from a couch. There is nothing else on screen, so scale
// it with the resolution, like the Dynamic setting (2x in 1920x1080), whatever the player's
// own. The other maps are left to Revision.
event ResizeRoot(Canvas Canvas)
{
    local PlayerPawnExt P;
    local int mult;

    P = GetPlayerPawn();
    if ((P == None) || (InStr(Caps(string(P.Level)), "00_INTRO.") != 0))
    {
        Super.ResizeRoot(Canvas);
        return;
    }

    mult = Max(1, Min(int(Canvas.ClipX / HorizontalDivisor), int(Canvas.ClipY / VerticalDivisor)));
    ApplyRootWindowSettings(mult, mult, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, HALIGN_Left, VALIGN_Top,
        Canvas.ClipX / mult, Canvas.ClipY / mult);
    if ((hardcodedWidth != width) || (hardcodedHeight != height))
        ConfigureChild(0.0, 0.0, hardcodedWidth, hardcodedHeight);
    ClampMousePosition();
}

function RegisterNavControllers()
{
    // Concrete nav controller classes are added per-task as controllers
    // come online (Tasks 8-19). Registrations will be uncommented here
    // as each controller class is implemented.
    //
    // Persona screens:
    RegisterNav(Class'DeusEx.PersonaScreenInventory',     Class'InvNavController');
    RegisterNav(Class'DeusEx.PersonaScreenHealth',        Class'HealthNavController');
    RegisterNav(Class'DeusEx.PersonaScreenAugmentations', Class'AugsNavController');
    RegisterNav(Class'DeusEx.PersonaScreenSkills',        Class'SkillsNavController');
    RegisterNav(Class'DeusEx.PersonaScreenGoals',         Class'GoalsNavController');
    RegisterNav(Class'DeusEx.PersonaScreenConversations', Class'ConvNavController');
    RegisterNav(Class'DeusEx.PersonaScreenImages',        Class'ImagesNavController');
    RegisterNav(Class'DeusEx.PersonaScreenLogs',          Class'LogsNavController');

    // MedBot aug installation screen — separate from the normal aug persona screen.
    RegisterNav(Class'DeusEx.HUDMedBotAddAugsScreen', Class'AugInstallNavController');

    // Standalone modal devices: numeric keypad (coded doors), MedBot
    // health-only variant of PersonaScreenHealth, and the RepairBot
    // recharge popup. See docs/superpowers/specs/2026-05-15-modal-devices-nav-design.md.
    RegisterNav(Class'DeusEx.HUDKeypadWindow',       Class'KeypadNavController');
    RegisterNav(Class'DeusEx.HUDMedBotHealthScreen', Class'MedBotHealthNavController');
    RegisterNav(Class'DeusEx.HUDRechargeWindow',     Class'RechargeNavController');

    // MenuUIMenuWindow subclasses: title/pause-root MenuMain, the
    // Settings sub-menu opened from MenuMain → Settings, and the
    // difficulty picker opened by the New Game flow. All three share
    // the winButtons[] shape that MenuMainNavController drives.
    RegisterNav(Class'DeusEx.MenuMain',             Class'MenuMainNavController');
    RegisterNav(Class'DeusEx.MenuSettings',         Class'MenuMainNavController');
    RegisterNav(Class'DeusEx.MenuSelectDifficulty', Class'MenuMainNavController');
    // Revision port: generic fallback for any other button-list menu (Revision adds its
    // own, e.g. RevMenuNewGame2, the Story/... campaign choice before the difficulty).
    // FindNavIndex prefers the most-derived match, so the specific entries above win.
    RegisterNav(Class'DeusEx.MenuUIMenuWindow',     Class'MenuMainNavController');

    // Options sub-screens: MenuUIScreenWindow subclasses using the
    // standard choices[] pattern. Driven by OptionsNavController.
    RegisterNav(Class'DeusEx.MenuScreenOptions',      Class'OptionsNavController');
    RegisterNav(Class'DeusEx.MenuScreenDisplay',      Class'OptionsNavController');
    RegisterNav(Class'DeusEx.MenuScreenSound',        Class'OptionsNavController');
    RegisterNav(Class'DeusEx.MenuScreenControls',     Class'OptionsNavController');
    RegisterNav(Class'DeusEx.MenuScreenAdjustColors', Class'OptionsNavController');
    RegisterNav(Class'DeusEx.MenuScreenBrightness',   Class'OptionsNavController');
    RegisterNav(Class'MenuScreenController',          Class'OptionsNavController');
    RegisterNav(Class'MenuScreenAutoSave',            Class'OptionsNavController');
    RegisterNav(Class'MenuScreenGameplay',            Class'OptionsNavController');
    RegisterNav(Class'MenuScreenCheats',              Class'OptionsNavController');
    RegisterNav(Class'MenuScreenCheatList',           Class'OptionsNavController');
    // Revision port: Revision's own option screens use the same choices[]
    // pattern (several have Next / Previous page action buttons, reached
    // through the action bar). Subclasses (HDTP pages 3-5, Revision page 2,
    // custom difficulty 2-4, game modes 2-7) match through their parent.
    RegisterNav(Class'Revision.RevMenuScreenOptions',          Class'OptionsNavController');
    RegisterNav(Class'DeusEx.MenuScreenHDTP',                  Class'OptionsNavController');
    RegisterNav(Class'DeusEx.MenuScreenHDTPPage2',             Class'OptionsNavController');
    RegisterNav(Class'DeusEx.MenuScreenHDTPPage6',             Class'OptionsNavController');
    RegisterNav(Class'Revision.RevMenuScreenRevision',         Class'OptionsNavController');
    RegisterNav(Class'Revision.RevMenuScreenBiomodShifter',    Class'OptionsNavController');
    RegisterNav(Class'Revision.RevMenuScreenCustomDifficulty1', Class'OptionsNavController');
    RegisterNav(Class'Revision.RevMenuScreenGameModes',        Class'OptionsNavController');
    RegisterNav(Class'Revision.RevMenuScreenSurvivalWave',     Class'OptionsNavController');
    // Revision port: Revision's stats screens (list + category arrows).
    RegisterNav(Class'Revision.RevStatsMenu',        Class'StatsNavController');
    RegisterNav(Class'Revision.RevGlobalStatsMenu',  Class'StatsNavController');
    RegisterNav(Class'Revision.RevAchievementsMenu', Class'StatsNavController');
    RegisterNav(Class'Revision.RevChallengeMenu',    Class'StatsNavController');
    // Revision port: Revision's On/Off lists (modifiers, item refusal, Lay-D).
    RegisterNav(Class'Revision.RevMenuCustomOptionsBase', Class'ToggleListNavController');
    RegisterNav(Class'Revision.RevMenuScreenItemRefusal', Class'ToggleListNavController');
    RegisterNav(Class'Revision.RevMenuScreenLayD',        Class'ToggleListNavController');
    // Omitted on purpose: MenuScreenCustomizeKeys (Keyboard/Mouse). Rebinding
    // keys from the pad could break the pad's own bindings; it stays usable
    // with keyboard and mouse.

    // New Game screen — Real Name field + portrait + skills list +
    // action bar. A on the name field opens the on-screen keyboard.
    // editCodeName stays excluded from gamepad nav: vanilla marks it
    // read-only (SetSensitivity(False)).
    RegisterNav(Class'DeusEx.MenuScreenNewGame', Class'NewGameNavController');

    // List-shape menu screens.
    RegisterNav(Class'DeusEx.MenuScreenLoadGame',   Class'LoadGameNavController');
    RegisterNav(Class'DeusEx.MenuScreenSaveGame',   Class'SaveGameNavController');
    RegisterNav(Class'DeusEx.MenuScreenThemesLoad', Class'ThemesLoadNavController');
    RegisterNav(Class'DeusEx.MenuScreenThemesSave', Class'ThemesSaveNavController');

    // Modal confirmation dialogs (Quit, Overwrite, Delete confirm,
    // AskToTrain, intro/training warnings, etc.).
    RegisterNav(Class'DeusEx.MenuUIMessageBoxWindow', Class'MessageBoxNavController');

    // In-world conversation windows. ConWindowActive is the third-person
    // interactive conversation (with choice list); ConWindow is the
    // first-person non-interactive variant. Both are NewChild'd onto
    // root (not PushWindow'd), so they don't appear in GetTopWindow();
    // the controller's AllowsMenuToggle=false routes B and gates
    // Start/Back. See ConversationNavController for binding details.
    //
    // The launcher (launcher/src/SubTitleFix.cpp) hooks NewChild and
    // silently swaps DeusEx.ConWindowActive for its own
    // DXController.ConWindowActive2 (a widescreen subtitle fix), so the
    // runtime class is the subclass. FindNavIndex matches on exact class
    // identity, so we register both — the base class for any caller that
    // bypasses the launcher swap, and the subclass for the normal path.
    RegisterNav(Class'DeusEx.ConWindow',           Class'ConversationNavController');
    RegisterNav(Class'DeusEx.ConWindowActive',     Class'ConversationNavController');
    RegisterNav(Class'DXController.ConWindowActive2', Class'ConversationNavController');
    RegisterNav(Class'DXController.DXCConWindowActive', Class'ConversationNavController');

    // In-world network terminals. Phase 1: shell dispatch + Computer
    // pane sub-controllers (Login/Bulletins/Email/SpecialOptions/ATM*).
    // ComputerScreenSecurity sub-controller is Phase 2; Security
    // terminals still register here so the shell-level B / pane-cycling
    // / Logout paths work on them.
    //
    // NetworkTerminal itself is abstract; registered for defensive
    // completeness only — FindNavIndex is exact-class-match so each
    // concrete subclass needs its own line.
    RegisterNav(Class'DeusEx.NetworkTerminalPersonal', Class'NetworkTerminalNavController');
    RegisterNav(Class'DeusEx.NetworkTerminalPublic',   Class'NetworkTerminalNavController');
    RegisterNav(Class'DeusEx.NetworkTerminalATM',      Class'NetworkTerminalNavController');
    RegisterNav(Class'DeusEx.NetworkTerminalSecurity', Class'NetworkTerminalNavController');
    RegisterNav(Class'DeusEx.NetworkTerminal',         Class'NetworkTerminalNavController');
    // The ATM actor hardcodes InvokeUIScreen(Class'ATMWindow') —
    // ATMWindow is a "dummy" backwards-compat subclass of
    // NetworkTerminalATM and is the class actually pushed for every
    // ATM. NetworkTerminalATM itself is never instantiated. Since
    // FindNavIndex is exact-class-match, ATMWindow needs its own
    // entry (cf. the ConWindowActive / ConWindowActive2 pair above).
    RegisterNav(Class'DeusEx.ATMWindow',               Class'NetworkTerminalNavController');

    // Omitted: MenuScreenRGB          — tab-based, complex color picker controls.
}

function RegisterNav(Class<Window> screenClass, Class<MenuNavController> navClass)
{
    if (navCount >= ArrayCount(navClasses))
        return;
    navScreenKeys[navCount] = screenClass;
    navClasses[navCount] = navClass;
    navInstances[navCount] = None;  // lazy instantiation on first attach
    navCount++;
}

function MenuNavController GetOrCreateNav(int idx)
{
    if (navInstances[idx] == None && navClasses[idx] != None)
        navInstances[idx] = new(None) navClasses[idx];
    return navInstances[idx];
}

function int FindNavIndex(Class screenClass)
{
    local int i, best;
    for (i = 0; i < navCount; i++)
    {
        if (navScreenKeys[i] == screenClass)
            return i;
    }
    // Revision port: Revision replaces most stock screens with its own subclasses
    // (MenuMain -> RevMenuMain, PersonaScreenInventory -> RevPersonaScreenInventory...,
    // see RevRootWindow/RFRootWindow.MutateNewChild). No exact match: take the
    // registered stock class the screen derives from.
    // Most-derived registered ancestor wins (a Revision subclass of a medbot screen
    // must map to the medbot controller, not to the persona tab it also derives from).
    best = -1;
    if (screenClass != None)
        for (i = 0; i < navCount; i++)
        {
            if (navScreenKeys[i] != None && ClassIsChildOf(screenClass, navScreenKeys[i])
                && (best < 0 || ClassIsChildOf(navScreenKeys[i], navScreenKeys[best])))
                best = i;
        }
    return best;
}

// Walk root's direct children (top-of-z-stack first) and stop at the
// topmost modal screen — a DeusExBaseWindow direct child of root. That
// predicate cleanly separates modal screens (PushWindow'd menus,
// conversations, datacubes — all inherit ModalWindow via
// DeusExBaseWindow) from the always-present HUD-style children
// (hud, actorDisplay, scopeView, radial, focusOverlay, keyboard —
// all extend Window directly, NOT DeusExBaseWindow). Returns:
//
//   (controller, screen) when the topmost modal is registered.
//   (None,       screen) when the topmost modal is not registered
//                        (e.g., MenuScreenCustomizeKeys) —
//                        SwitchActiveNav then clears activeNav so
//                        D-pad/A/X don't drive a screen beneath the
//                        visible modal.
//   (None,       None)   when no modal is foregrounded (gameplay).
//
// The walk STOPS at the topmost modal; it does not skip an unregistered
// modal to find a registered screen beneath it.
//
// Why this is called from Tick instead of from DescendantRemoved:
// PopWindow runs `oldWindow.Destroy()` BEFORE `newWindow.Show()`, and
// Hide() unlinks the parent from root's child list. That means
// DescendantRemoved fires while the parent is still hidden+unlinked
// and this walk would return None for the back-nav case (verified by
// the test 2 log capture for Bug 5 — `DETACH MenuSelectDifficulty`
// with no matching `ATTACH MenuMain` follow-up). Tick runs between
// frames, after Show() has relinked the parent into the child list,
// so the parent is found then. Tick reconciliation is the canonical
// source of truth; DescendantAdded is retained as a same-frame
// optimization for the push case (no Hide/Show transition there).
function MenuNavController FindTopmostModalNav(out Window outScreen)
{
    local Window c;
    local int idx;

    outScreen = None;
    c = GetTopChild();
    while (c != None)
    {
        if (DeusExBaseWindow(c) != None && c.GetParent() == Self)
        {
            outScreen = c;
            idx = FindNavIndex(c.Class);
            if (idx >= 0)
                return GetOrCreateNav(idx);
            return None;
        }
        c = c.GetLowerSibling();
    }
    return None;
}

// Switch activeNav. Detaches the current one, attaches `desired` to
// `desiredScreen`. Either may be None.
function SwitchActiveNav(MenuNavController desired, Window desiredScreen)
{
    if (activeNav == desired
        && (desired == None || activeNav.screen == desiredScreen))
        return;

    if (activeNav != None)
    {
        if (activeNav.screen != None)
            class'DXControllerDebug'.static.NavLog(
                "DXC-NAV SWITCH detach=" $ string(activeNav.screen.Class));
        activeNav.Detach();
    }
    activeNav = desired;
    if (activeNav != None)
    {
        activeNav.Attach(desiredScreen);
        class'DXControllerDebug'.static.NavLog(
            "DXC-NAV SWITCH attach=" $ string(desiredScreen.Class));

        // Raise the focus overlay so it draws on top of the newly-
        // attached modal screen. PushWindow / NewChild add the modal
        // at the top of the z-stack (above focusOverlay's
        // InitWindow-time position), so without this the focus frame
        // would render behind the modal. For most persona screens the
        // backgrounds are translucent enough that the frame shows
        // through anyway, but ConWindowActive's lowerConWindow draws
        // an opaque modulated tile that hides the frame entirely.
        if (focusOverlay != None)
            focusOverlay.Raise();

        // Keep the legend overlay above the newly-attached modal too.
        if (hintOverlay != None)
            hintOverlay.Raise();

        // Initial menu open arrives here (mode is already CM_Gamepad from
        // InitWindow, so NoticeGamepadActivity won't fire). Hide the cursor
        // unless the user is in CM_Mouse from a prior session.
        if (cursorMode == CM_Gamepad)
        {
            ShowCursor(False);
            GetCursorPos(lastCursorX, lastCursorY);
        }
    }
    else
    {
        // Detached to no registered nav — either gameplay or an unregistered
        // modal that needs mouse/keyboard. Return cursor to engine default.
        ShowCursor(True);
    }
}

// Open the gamepad on-screen keyboard targeting `target`. `label` is
// drawn at the top of the keyboard panel (e.g. "ENTER USERNAME").
// `allowedChars`, when non-empty, restricts which keys insert (see
// OnScreenKeyboardWindow.allowedChars).
// Invoked by nav controllers from their A-on-text-field handlers.
function OpenKeyboard(EditWindow target, Window ownerScreen, string label,
                      optional string allowedChars, optional bool bAllowLowerCase,
                      optional string startLabel)
{
    if (keyboard == None || target == None)
        return;
    keyboard.Open(target, ownerScreen, label, allowedChars, bAllowLowerCase,
                  startLabel);
}

// Override of the DeusExRootWindow.GamepadNavLog hook: forwards DeusEx-side
// nav diagnostics into the bNavDebugLog gate.
function GamepadNavLog(coerce string msg)
{
    class'DXControllerDebug'.static.NavLog(msg);
}

function GamepadDebugLog(coerce string msg)
{
    class'DXControllerDebug'.static.DebugLog(msg);
}

// Override of the DeusExRootWindow.CloseGamepadKeyboard hook. Called
// from ComputerUIWindow's IK_Escape handler so a physical-keyboard Esc
// dismisses the on-screen keyboard. Returns true if the keyboard was
// open and has now been closed.
function bool CloseGamepadKeyboard()
{
    if (keyboard != None && keyboard.bOpen)
    {
        keyboard.CloseKbd("Esc");
        if (activeNav != None)
            activeNav.KeyboardClosed();
        return true;
    }
    return false;
}

// Engine-event-driven nav attach/detach. Fires on every ancestor when
// a child enters or leaves the native window tree, while the descendant
// pointer is still valid (vanilla HUDBarkDisplay.DescendantRemoved
// calls descendant.IsA(...), proving safety).
//
// DescendantAdded uses direct descendant.Class lookup because the
// engine fires this event before the new child is reachable via
// GetTopChild (verified empirically: a GetTopChild walk here misses
// the freshly-pushed screen). This stays a same-frame attach for push,
// which has no Hide/Show transition that would invalidate state.
//
// DescendantRemoved cannot re-derive activeNav reliably: when a
// sub-menu is popped, PopWindow runs Destroy (firing this event) BEFORE
// Show on the underlying parent, so the parent is still hidden and
// unlinked from root's child list. The walk would miss it. Instead,
// DescendantRemoved just clears activeNav defensively if the active
// screen is going away, and Tick re-resolves on the next frame after
// Show has settled the tree. See FindTopmostModalNav.
event DescendantAdded(Window descendant)
{
    local int idx;
    local bool bIsModalScreen;
    local string parentName;  // diagnostic
    local PersonaScreenBaseWindow persona;
    local DeusExPlayer p;

    Super.DescendantAdded(descendant);

    if (descendant == None)
    {
        class'DXControllerDebug'.static.NavLog("DXC-NAV DESC-ADD descendant=None");  // diagnostic
        return;
    }

    // Track the most recently opened persona tab so closing via any
    // path (B/Joy2 → Escape → PopWindow, keyboard Esc, mouse) restores
    // the right tab on next open. TogglePlayerMenuWindow's own save is
    // redundant once this fires but harmless. FindPersonaScreenIndex
    // filters to the 8 registered tab classes, excluding medbot
    // subclasses (HUDMedBotAddAugsScreen, HUDMedBotHealthScreen) which
    // are not valid InvokeUIScreen targets outside their medbot context.
    persona = PersonaScreenBaseWindow(descendant);
    if (persona != None && FindPersonaScreenIndex(persona.Class) >= 0)
    {
        if (GetControllerConsole() != None)
        {
            // Ours is only for the bigger inventory: MutateNewChild chooses each time.
            if (DXCPersonaScreenInventory(persona) != None)
                GetControllerConsole().LastPersonaScreen = Class'DeusEx.PersonaScreenInventory';
            else
                GetControllerConsole().LastPersonaScreen = persona.Class;
        }
    }

    if (descendant.GetParent() != None)
        parentName = string(descendant.GetParent().Class);
    else
        parentName = "None";
    class'DXControllerDebug'.static.NavLog(
        "DXC-NAV DESC-ADD class=" $ string(descendant.Class)
        $ " parent=" $ parentName
        $ " isModal=" $ string(DeusExBaseWindow(descendant) != None)
        $ " parentIsSelf=" $ string(descendant.GetParent() == Self));

    // Radial cancel-on-UI-takeover. PushWindow only accepts
    // DeusExBaseWindow subclasses, so that cast cleanly excludes the
    // root's HUD-style children (hud, scopeView, actorDisplay, radial,
    // focusOverlay) and every grandchild built during InitWindow.
    bIsModalScreen = DeusExBaseWindow(descendant) != None
                     && descendant.GetParent() == Self;
    if (radial != None && radial.bOpen && bIsModalScreen)
    {
        radial.OnTopWindowPushed(descendant);
    }

    // Tree-mutation notification for the active controller: lets it
    // invalidate cached child-window pointers when vanilla rebuilds part
    // of its screen's subtree in place (e.g. medbot PopulateAugCanList
    // after an install — no top-window change, so no re-attach). Not
    // filtered to the active screen's subtree; controllers filter by
    // class. See MenuNavController.OnScreenDescendantAdded.
    if (activeNav != None)
        activeNav.OnScreenDescendantAdded(descendant);

    // Computer-pane screen swap inside a network terminal. The inner
    // ComputerScreenX windows are children of the NetworkTerminal, not
    // of root, so they don't match the nav registry and aren't modal —
    // they would otherwise fall through unnoticed. Hand the genuine
    // new-screen pointer to the active terminal dispatcher so it does
    // not have to detect swaps by an unreliable pointer compare: UE1
    // reuses the freed object slot when ShowScreen destroys the old
    // screen and allocates the new one, so the new winComputer can be
    // pointer-equal to the old (see
    // NetworkTerminalNavController.OnComputerScreenChanged).
    //
    // ComputerUIWindow cleanly isolates the Computer-pane screen:
    // winHack / winHackAccounts extend HUDBaseWindow, not ComputerUIWindow.
    if (ComputerUIWindow(descendant) != None
        && NetworkTerminalNavController(activeNav) != None
        && activeNav.screen != None
        && activeNav.screen == descendant.GetParent())
    {
        NetworkTerminalNavController(activeNav).OnComputerScreenChanged(
            ComputerUIWindow(descendant));
        return;
    }

    // Direct registry match on the just-added descendant. We can't
    // walk GetTopChild here — the engine fires this event before the
    // new child is in root's child list.
    idx = FindNavIndex(descendant.Class);
    class'DXControllerDebug'.static.NavLog(
        "DXC-NAV DESC-ADD FindNavIndex result idx=" $ string(idx));  // diagnostic
    if (idx >= 0)
    {
        SwitchActiveNav(GetOrCreateNav(idx), descendant);
        return;
    }

    // Unregistered DeusExBaseWindow pushed as a direct child of root
    // (e.g., MenuScreenCustomizeKeys — out of scope for this controller
    // pass): clear activeNav so the underlying screen's nav doesn't
    // continue handling D-pad / A / X under the new visible modal. B
    // still works (synthesises IK_Escape on top window), so the user
    // can back out.
    if (bIsModalScreen)
        SwitchActiveNav(None, None);
}

event DescendantRemoved(Window descendant)
{
    Super.DescendantRemoved(descendant);

    // Our own windows are destroyed too, one by one, when a level is loaded: forget each of them at
    // once. The checks below read the keyboard for every window destroyed after it, and reading a
    // destroyed window can crash the game.
    if (descendant == keyboard)
        keyboard = None;
    if (descendant == radial)
        radial = None;
    if (descendant == focusOverlay)
        focusOverlay = None;
    if (descendant == hintOverlay)
        hintOverlay = None;
    if (descendant == autoSaveToast)
        autoSaveToast = None;
    if (descendant == titledScreen)
        titledScreen = None;

    // Force the keyboard closed when the screen owning its target
    // field is torn down. This catches an inner ComputerScreenX swap
    // (e.g. a successful login), where the removed descendant is the
    // inner screen — not activeNav.screen, which is the NetworkTerminal
    // shell. Whole-terminal teardown also destroys the inner screen
    // first, so this check covers that case too; the activeNav block
    // below is defence in depth.
    if (keyboard != None && keyboard.bOpen && keyboard.targetScreen == descendant)
        keyboard.ForceClose();

    // Tree-mutation notification, mirror of the DescendantAdded pump.
    // Removal is the load-bearing edge for in-place rebuilds that only
    // shrink (installing the LAST medbot canister destroys rows and adds
    // none). Skipped when the active screen itself is going away — the
    // SwitchActiveNav(None, None) below detaches the controller, which
    // resets all of its cached state anyway.
    if (activeNav != None && descendant != activeNav.screen)
        activeNav.OnScreenDescendantRemoved(descendant);

    // The active screen is being torn down — drop activeNav now so
    // VirtualKeyPressed / MenuFocusOverlay don't dereference the
    // destroyed window during the rest of this frame. Don't try to
    // re-resolve the new top here: in the back-nav-from-hidden-parent
    // case the parent is still hidden+unlinked at this moment and the
    // walk would return None anyway. Tick re-resolves post-Show.
    if (activeNav != None && activeNav.screen == descendant)
    {
        // The screen owning any open on-screen keyboard target is
        // going away — force the keyboard closed before its target
        // field is destroyed.
        if (keyboard != None && keyboard.bOpen)
            keyboard.ForceClose();
        SwitchActiveNav(None, None);
    }
}

// A ClientTravel has been scheduled (hook chain: engine SetClientTravel
// → DeusExPlayer.PreTravel → DeusExRootWindow.PreTravelNotify). On the
// next engine Tick, DeusEx's Browse destroys and hard-deletes the
// player's Augmentation actors, then LoadMap paints this window tree
// one final time for the loading screen — with no ref-nulling for
// window-held actor refs. Close the wheel (cancel, not apply — a held
// trigger must not equip/toggle on travel) and drop its cached actor
// refs so that final paint touches no old-level actor. See
// development.md "Mission travel hard-deletes the player's aug/skill
// actors".
function PreTravelNotify()
{
    if (radial != None)
        radial.OnPreTravel();
}

// Per-frame work, run between frames after the engine has settled any
// in-flight Hide/Show / PushWindow / PopWindow transitions. Three jobs:
//
//   1. Reconcile activeNav against the visible top-of-stack. The
//      engine-event-driven attach in DescendantAdded handles the push
//      case in the same frame, but DescendantRemoved can't reach
//      a hidden parent that PopWindow has yet to Show. Tick is the
//      canonical resolver — SwitchActiveNav early-exits when nothing
//      has changed, so the steady-state cost is one short sibling walk.
//
//   2. Detect mouse motion while the cursor is hidden. ShowCursor(False)
//      suppresses script-level MouseMoved, so polling GetCursorPos is
//      the only signal that the user grabbed the mouse.
//
//   3. Retry deferred focus init. Some screens (PersonaScreenInventory
//      in particular) populate dynamic children — winItems contents —
//      inside InitWindow AFTER DescendantAdded fires, so InitFocus
//      called from Attach finds an empty container. Tick runs once the
//      screen is fully initialized, so the retry succeeds. The DXC-NAV
//      TICK-INIT log is the diagnostic that Tick on subclasses fires
//      in this codebase.
function Tick(float deltaSeconds)
{
    local float curX, curY;
    local Window topScreen;
    local MenuNavController topNav;
    local int frameMs, nowClockMs;
    local string topName;

    Super.Tick(deltaSeconds);

    // === Diagnostic: wall-clock frame-time spike detector ===
    // The menu pauses the game (DeusExRootWindow.UIPauseGame), so
    // Level.TimeSeconds freezes during a menu-open stall and can't time
    // it. LevelInfo's wall-clock fields keep advancing and dodge the
    // engine's DeltaTime clamp, so a multi-second native package-load
    // stall surfaces here as one oversized frameMs on the wake-up Tick
    // (no script runs while the engine is blocked loading). frameMs is
    // reported below, once topScreen is known.
    frameMs = 0;
    if (parentPawn != None)
    {
        nowClockMs = ((parentPawn.Level.Hour * 60 + parentPawn.Level.Minute) * 60
                      + parentPawn.Level.Second) * 1000 + parentPawn.Level.Millisecond;
        if (lastTickClockMs != 0)
        {
            frameMs = nowClockMs - lastTickClockMs;
            if (frameMs < 0)        // sampled across midnight
                frameMs += 86400000;
        }
        lastTickClockMs = nowClockMs;
    }
    // === End diagnostic ===

    // Drive the periodic autosave (timer, guards, rotation, toast countdown).
    if (autoSave != None)
        autoSave.Poll(deltaSeconds);

    // 1. activeNav reconciliation. Runs first so the cursor-poll and
    //    focus-retry blocks below see the up-to-date activeNav.
    topNav = FindTopmostModalNav(topScreen);

    // Top-screen identity transitions: edge-triggered and low-volume, so
    // logged unconditionally — the ticket-log record of top-level nav state.
    if (topScreen != None && string(topScreen.Class) != lastDiagTopName)
    {
        Log("DXC-NAV TICK-TOP topScreen=" $ string(topScreen.Class)
            $ " idx=" $ string(FindNavIndex(topScreen.Class))
            $ " hasNav=" $ string(topNav != None));
        lastDiagTopName = string(topScreen.Class);
    }
    else if (topScreen == None && lastDiagTopName != "None")
    {
        Log("DXC-NAV TICK-TOP topScreen=None");
        lastDiagTopName = "None";
    }

    // === Diagnostic: report a frame-time spike flagged above, tagged with
    // the screen now on top (e.g. MenuMain for the slow main-menu open).
    // Also catches gameplay-side load hitches, where topScreen is None. ===
    if (frameMs >= 500)
    {
        if (topScreen != None)
            topName = string(topScreen.Class);
        else
            topName = "None";
        // Rare (>=500 ms frames only) and unconditional: stall evidence in
        // every ticket log.
        Log("DXC-PERF slow-frame ms=" $ string(frameMs)
            $ " top=" $ topName
            $ " hasNav=" $ string(topNav != None));
    }

    SwitchActiveNav(topNav, topScreen);
    SyncScopeZoom();
    KeepFirstMaps(topScreen);
    KeepLogOnRestart(topScreen);
    SyncHDTPRows(topScreen);

    // D-pad held to look round a corner and let go in a menu: the menu gets the release,
    // not the console, and the third-person view stayed on while walking.
    // Same for Alt (Alt+Tab): its release could be missed.
    if (IsAnyUIForeground() && (GetControllerConsole() != None))
    {
        GetControllerConsole().LeanSide = 0;
        GetControllerConsole().bAltHeld = false;
    }

    // 2. Mouse-grab detection while cursor is hidden.
    if (cursorMode == CM_Gamepad && activeNav != None)
    {
        GetCursorPos(curX, curY);
        if (curX != lastCursorX || curY != lastCursorY)
        {
            cursorMode = CM_Mouse;
            ShowCursor(True);
            Log("DXC-CURSOR mode=mouse (poll)");
        }
    }

    // 2.5 Recover focus if the focused window was Destroyed underneath the
    //     active controller (an inventory item dropped or used up). UE1
    //     leaves activeNav.focused dangling; without this, the very next
    //     MenuFocusOverlay.DrawWindow would dereference it and crash. Runs
    //     before the deferred-init block below so a base-class reseed lands
    //     this same frame; InvNavController re-homes focus to the nearest
    //     neighbour instead of restarting.
    if (activeNav != None && activeNav.focused != None && !activeNav.IsFocusedLive())
        activeNav.OnFocusedDestroyed();

    // 3. Deferred focus init for screens whose children populate lazily.
    //    Gated on bFocusInitDone, not `focused == None`: list/scroll
    //    controllers keep `focused == None` permanently, so the old
    //    sentinel re-ran InitFocus every frame and undid the player's
    //    navigation. See the persona-screen-nav-fixes design doc.
    if (activeNav != None && !activeNav.bFocusInitDone && activeNav.screen != None)
    {
        activeNav.InitFocus();
        if (activeNav.focused != None)
            activeNav.bFocusInitDone = true;
        // Fires once when init completes — whether the flag was set just
        // above (grid/menu controllers) or inside InitFocus itself
        // (list/scroll controllers).
        if (activeNav.bFocusInitDone)
            class'DXControllerDebug'.static.NavLog(
                "DXC-NAV TICK-INIT screen=" $ string(activeNav.screen.Class));
    }

    // 4. Drive the active controller's per-frame hook. MenuNavController
    //    is Object-scoped so the engine doesn't tick it directly; this
    //    is the manual pump. NetworkTerminalNavController uses it for
    //    winComputer screen-swap detection; most controllers no-op.
    if (activeNav != None)
        activeNav.NavTick(deltaSeconds);

    // 5. Last, once the buttons have their final text for this frame.
    if (topScreen != None)
    {
        HideShortcutLetters(topScreen);
        RenameResetButton(MenuUIWindow(topScreen));
        TranslateScreenTitles(PersonaScreenBaseWindow(topScreen));
        FixAugTitle(PersonaScreenAugmentations(topScreen));
    }
}

// The name of the selected augmentation, on the pages of the augmentations screen: the names
// corrected below are not always those shown there. Looked at every frame, changed only when wrong.
function FixAugTitle(PersonaScreenAugmentations screen)
{
    local Window child;
    local TextWindow title;
    local string text, fixed;

    if ((screen == None) || (screen.winInfo == None))
        return;
    for (child = screen.winInfo.GetTopChild(); child != None; child = child.GetLowerSibling())
    {
        title = TextWindow(child);
        if (title == None)
            continue;
        text = title.GetText();
        fixed = class'DXCConWindowActive'.static.FixLine(text);
        if (fixed != text)
            title.SetText(fixed);
    }
}

// Messages written in English in the game's own code, whatever the language: "Head shot! 3 point
// bonus", "Distance bonus! 2 points", "You earned". Nothing changes in English.
function string TranslateMessage(string msg)
{
    local string part, points;
    local int i;

    if (Left(msg, 10) == "Head shot!")
        part = "Head shot! % point bonus";
    else if (Left(msg, 15) == "Distance bonus!")
        part = "Distance bonus! % points";
    else if (Left(msg, 11) == "You earned ")
        return class'DXCText'.static.Tr("You earned ") $ Mid(msg, 11);
    else
        return msg;

    i = InStr(part, "%");
    points = string(int(Mid(msg, i)));
    part = class'DXCText'.static.Tr(part);
    i = InStr(part, "%");
    return Left(part, i) $ points $ Mid(part, i + 1);
}

function bool ClientMessage(coerce string Msg, optional name Type, optional bool bBeep)
{
    return Super.ClientMessage(TranslateMessage(Msg), Type, bBeep);
}

// The same for "XP - Next:", on the augmentations screen of the Human Revolution style, and
// the names of the augmentations the translation got wrong.
function TranslateScreenTitles(PersonaScreenBaseWindow screen)
{
    local Window child, inner;
    local PersonaTitleTextWindow title;
    local Augmentation aug;
    local DeusExPlayer player;
    local string text, label;

    if (screen == titledScreen)
        return;
    titledScreen = screen;
    if (screen == None)
        return;

    player = DeusExPlayer(parentPawn);
    // Not through AugmentationSystem.FirstAug: see DXCPlayer.SyncRadarAugs.
    if (player != None)
        foreach player.AllActors(Class'Augmentation', aug)
        {
            text = class'DXCConWindowActive'.static.FixLine(aug.AugmentationName);
            if (text != aug.AugmentationName)
                aug.AugmentationName = text;
        }

    label = class'DXCText'.static.Tr("XP - Next:");
    if (label == "XP - Next:")
        return;
    for (child = screen.GetTopChild(); child != None; child = child.GetLowerSibling())
        for (inner = child.GetTopChild(); inner != None; inner = inner.GetLowerSibling())
        {
            title = PersonaTitleTextWindow(inner);
            if (title == None)
                continue;
            text = title.GetText();
            if (Left(text, 10) == "XP - Next:")
                title.SetText(label $ Mid(text, 10));
        }
}

// The French translation of the game calls Restore Defaults "Annuler changements" (cancel the
// changes), which is not what it does. Nothing changes in a language without its own text.
function RenameResetButton(MenuUIWindow menu)
{
    local int i, action;
    local string label;

    if (menu == None)
        return;
    label = class'DXCText'.static.Tr("Restore Defaults");
    if (label == "Restore Defaults")
        return;
    for (i = 0; i < ArrayCount(menu.actionButtons); i++)
    {
        action = menu.actionButtons[i].action;
        if ((action == 3) && (menu.actionButtons[i].btn != None)       // MenuUIWindow's AB_Reset
            && (menu.actionButtons[i].btn.buttonText != label))
        {
            menu.actionButtons[i].btn.buttonText = label;
            menu.actionButtons[i].btn.AskParentForReconfigure();
        }
    }
}

// The keyboard shortcut is the underlined letter of a button. When the word does not have it,
// it is added behind: "Equip (U)", and most buttons of the French translation. Useless with a
// gamepad: not shown any more. Only the text drawn is changed, not through SetButtonText,
// which also sets the key: the shortcut itself stays.
function HideShortcutLetters(Window w)
{
    local Window child;
    local MenuUIBorderButtonWindow menuButton;
    local PersonaBorderButtonWindow personaButton;
    local string text;

    menuButton = MenuUIBorderButtonWindow(w);
    if (menuButton != None)
    {
        text = WithoutShortcutLetter(menuButton.buttonText);
        if (text != menuButton.buttonText)
        {
            menuButton.buttonText = text;
            menuButton.AskParentForReconfigure();
        }
        return;
    }
    personaButton = PersonaBorderButtonWindow(w);
    if (personaButton != None)
    {
        text = WithoutShortcutLetter(personaButton.buttonText);
        if (text != personaButton.buttonText)
        {
            personaButton.buttonText = text;
            personaButton.AskParentForReconfigure();
        }
        return;
    }
    for (child = w.GetTopChild(); child != None; child = child.GetLowerSibling())
        HideShortcutLetters(child);
}

// "Equip (|&U)" gives "Equip". Any other text is returned as it is.
function string WithoutShortcutLetter(string text)
{
    local int start, i;

    start = InStr(text, "(|&");
    if ((start <= 0) || (Mid(text, start + 4, 1) != ")"))
        return text;
    i = start;
    while ((i > 0) && (Mid(text, i - 1, 1) == " "))
        i--;
    return Left(text, i) $ Mid(text, start + 5);
}

// Override of the DeusExRootWindow.IsGamepadCursorMode hook. Vanilla
// code that force-shows the cursor (ConWindowActive's choice-list
// ShowCursor(True) calls) consults this at call time so it never
// overrides the gamepad cursor policy.
function bool IsGamepadCursorMode()
{
    return cursorMode == CM_Gamepad;
}

// Called by ControllerConsole at the top of every gamepad event handler.
function NoticeGamepadActivity()
{
    if (cursorMode == CM_Mouse)
    {
        cursorMode = CM_Gamepad;
        HideCursorAndClearHover();
        // Unconditional: the script-side half of every input-device handoff.
        Log("DXC-CURSOR mode=gamepad");
    }
}

function HideCursorAndClearHover()
{
    local Window top;
    // Hide the OS cursor sprite. RootWindow.ShowCursor is a native
    // (index 1522) inherited via DeusExRootWindow — same call vanilla
    // uses in MenuScreenCustomizeKeys and ConWindowActive.
    ShowCursor(False);
    GetCursorPos(lastCursorX, lastCursorY);
    // Clear any active hover state on buttons so vanilla hover visuals
    // don't compete with the gamepad focus highlight.
    top = GetTopWindow();
    if (top != None)
        ClearHoverRecursive(top);
}

function ClearHoverRecursive(Window w)
{
    local Window child;
    if (w == None)
        return;
    // MouseLeftWindow is the event Window fires when the mouse leaves a window.
    // Calling it unconditionally clears whatever "hovered" state vanilla sets
    // via MouseEnteredWindow. Verified against Extension/Classes/Window.uc:570.
    w.MouseLeftWindow();
    child = w.GetTopChild();
    while (child != None)
    {
        ClearHoverRecursive(child);
        child = child.GetLowerSibling();
    }
}

event MouseMoved(float newX, float newY)
{
    if (cursorMode == CM_Gamepad)
    {
        cursorMode = CM_Mouse;
        ShowCursor(True);
        Log("DXC-CURSOR mode=mouse");
    }
    Super.MouseMoved(newX, newY);
}

// For the nav controllers, which cannot name the keys (Object scope): is this direction of the
// D-pad held? 0, 0: the R-stick click.
function bool IsPadHeld(int dx, int dy)
{
    if (dx < 0)
        return IsKeyDown(IK_JoyPovLeft);
    if (dx > 0)
        return IsKeyDown(IK_JoyPovRight);
    if (dy < 0)
        return IsKeyDown(IK_JoyPovUp);
    if (dy > 0)
        return IsKeyDown(IK_JoyPovDown);
    return IsKeyDown(IK_Joy10);
}

event bool VirtualKeyPressed(EInputKey key, bool bRepeat)
{
    local DeusExPlayer p;
    local int dx, dy;
    local byte bkey;        // byte alias for key — HandleActivate takes byte,
                            // and UE1 rejects EInputKey→byte implicit coercion.
    local Window top;
    local string scrName;   // active screen class for the diagnostic log
    local bool superResult; // captured Super result for the fall-through log

    p = DeusExPlayer(parentPawn);
    bkey = key;             // EInputKey IS a byte; assignment (not cast) compiles.

    // Per-press diagnostic. Gated inside DebugLog (bGamepadDebugLog), so
    // the call is unconditional here. Logs every key reaching the root
    // handler and whether a nav controller is mounted; the matching
    // "unmatched" line below fires only when nothing here consumes the
    // press and it falls through to Super. Together they trace which
    // presses the gamepad layer handled vs. let bubble — the pair that
    // diagnosed the inventory drop/use crash.
    if (activeNav != None && activeNav.screen != None)
        scrName = string(activeNav.screen.Class);
    else
        scrName = "none";
    class'DXControllerDebug'.static.NavLog(
        "DXC-VKP key=" $ Mid(string(GetEnum(enum'EInputKey', key)), 3)
        $ "(" $ string(bkey) $ ") bRepeat=" $ string(bRepeat)
        $ " nav=" $ string(activeNav != None) $ " screen=" $ scrName);

    // Re-hide cursor on gamepad button presses. Console.state Menuing
    // doesn't forward IST_Press button events to global.KeyEvent (only
    // axes are forwarded in our override), so the Console-side
    // NoticeGamepadActivity hook misses every menu button press. Gate
    // on the gamepad key ranges so keyboard nav (Tab/arrows/Enter)
    // doesn't trigger an unwanted CM_Gamepad transition.
    //   200..215 = IK_Joy1..IK_Joy16
    //   240..243 = D-pad slots (IK_JoyPovUp..Right, 0xF0..0xF3)
    if ((bkey >= 200 && bkey <= 215) || (bkey >= 240 && bkey <= 243))
        NoticeGamepadActivity();

    // ---- On-screen keyboard owns input while open ----
    // The keyboard window does not reliably receive engine focus
    // (verified by play-test — SetFocusWindow on a root-child window
    // does not capture key dispatch). Gamepad keys do bubble up to this
    // root VirtualKeyPressed, the same path every nav controller relies
    // on, so intercept them here: D-pad / A / X / B all route into the
    // keyboard, and every key is consumed so nothing leaks to the
    // terminal beneath. (Physical-keyboard Esc is handled separately —
    // it is swallowed by ComputerUIWindow below the root.)
    if (keyboard != None && keyboard.bOpen)
    {
        keyboard.HandleKey(key, bRepeat);
        // B closes from inside HandleKey. Notify the active controller
        // on that closing edge so it can re-sync screen state against
        // the edited text (MenuNavController.KeyboardClosed).
        if (!keyboard.bOpen && activeNav != None)
            activeNav.KeyboardClosed();
        return true;
    }

    // ---- Close-menu buttons ----

    // B (Joy2): cancel one level. Three routes, in priority order:
    //   1. Sub-dialog ownership (radial wheel belt-assign): the active
    //      controller closes its sub-dialog via HandleActivate.
    //   2. In-world modal controllers (conversation, future keypad /
    //      computer): the controller overrides AllowsMenuToggle()
    //      to false; B routes to its HandleActivate so it can
    //      decide advance / commit / noop. These windows are
    //      NewChild'd on root (not PushWindow'd), so GetTopWindow()
    //      can't see them and Escape synthesis below would no-op.
    //   3. Default — synthesise IK_Escape on the topmost PushWindow,
    //      letting each menu screen's CancelScreen() or
    //      PostResult() handler run untouched:
    //        - MenuUIWindow-family screens: Escape -> CancelScreen() ->
    //          root.PopWindow() (per-screen overrides like
    //          MenuScreenNewGame.CancelScreen restoring skill points
    //          run as written).
    //        - MenuUIMessageBoxWindow: Escape -> PostResult(1) for YesNo
    //          ("No" path) or PostResult(0) for OK.
    //
    // Caveat: GetTopWindow() reflects the PushWindow stack only
    // (CLAUDE.md). Every menu screen and message box in scope is
    // PushWindow-stacked, so route 3 is correct for them.
    if (key == IK_Joy2 && !bRepeat)
    {
        if (activeNav != None && activeNav.subDialogActive != '')
        {
            activeNav.HandleActivate(bkey);
            return true;
        }

        if (activeNav != None && !activeNav.AllowsMenuToggle())
        {
            activeNav.HandleActivate(bkey);
            return true;
        }

        // Revision port: stands in for DXController's ComputerUIWindow gate
        // (Revision's DeusEx.u cannot be rebuilt): with the on-screen keyboard
        // open, B closes the keyboard instead of the terminal screen.
        if (CloseGamepadKeyboard())
            return true;

        // Revision port: a sub-page (HumanRev's augmentation pages) goes back
        // to its parent page first.
        if (activeNav != None && activeNav.HandleBack())
            return true;

        // A window that does not handle Escape itself (e.g. the credits,
        // CreditsScrollWindow) lets a real Escape bubble up to the root,
        // whose DeusExRootWindow handler pops it; do the same for B.
        top = GetTopWindow();
        if (top != None && !top.VirtualKeyPressed(IK_Escape, false))
            Super.VirtualKeyPressed(IK_Escape, false);
        return true;
    }

    // Revision port: the medical bot screens close with B or their Exit
    // button only, as their legend says; Back and Start do nothing there.
    if ((key == IK_Joy7 || key == IK_Joy8)
        && (HUDMedBotHealthScreen(GetTopWindow()) != None
            || HUDMedBotAddAugsScreen(GetTopWindow()) != None))
        return true;

    // Back (Joy7): close menu (panic exit, ignores sub-dialogs).
    // Gated by activeNav.AllowsMenuToggle() so an in-world modal
    // (conversation, future keypad / computer) can suppress the
    // toggle and prevent the persona menu stacking on top of itself.
    if (key == IK_Joy7 && !bRepeat)
    {
        if (activeNav != None && !activeNav.AllowsMenuToggle())
        {
            class'DXControllerDebug'.static.NavLog(
                "DXC-NAV BLOCK-MENU-TOGGLE key=Joy7");
            return true;
        }
        class'DXControllerDebug'.static.NavLog(
            "DXC-NAV BACK-RECV p=" $ string(p != None)
            $ " topPersona=" $ string(PersonaScreenBaseWindow(GetTopWindow()) != None));
        if (GetControllerConsole() != None)
            GetControllerConsole().TogglePlayerMenuWindow();
        return true;
    }

    // Start (Joy8): toggle menu when a game is running.
    // TogglePlayerMenuWindow has an internal "are we already at title?"
    // gate, so calling it unconditionally is safe — the vanilla gate
    // no-ops at the title screen. Gated by AllowsMenuToggle() for the
    // same reason as Joy7.
    if (key == IK_Joy8 && !bRepeat)
    {
        // A screen that binds Start to an action of its own (the
        // new-game screen's Start Game button) claims it first. The
        // on-screen keyboard intercept above already consumes every
        // key while open, so Start during name entry cannot reach here.
        if (activeNav != None && activeNav.ConsumesStartButton())
        {
            activeNav.HandleActivate(bkey);
            return true;
        }

        // Every screen with an OK button (the options and their pages): Start
        // presses it.
        if (PressOKButton())
            return true;

        if (activeNav != None && !activeNav.AllowsMenuToggle())
        {
            class'DXControllerDebug'.static.NavLog(
                "DXC-NAV BLOCK-MENU-TOGGLE key=Joy8");
            return true;
        }
        // Revision port: with no menu screen at all on the stack (e.g. the intro
        // cutscene), let Start reach its binding (ShowMainMenu), which skips the intro.
        if (GetTopWindow() == None)
            return false;
        if (GetControllerConsole() != None)
            GetControllerConsole().TogglePlayerMenuWindow();
        return true;
    }

    // ---- LB/RB tab traversal (persona screens only, no sub-dialog) ----

    if (PersonaScreenBaseWindow(GetTopWindow()) != None
        && (activeNav == None || activeNav.subDialogActive == ''))
    {
        if (key == IK_Joy5 && !bRepeat)
        {
            ShowAdjacentPersonaScreen(-1);
            return true;
        }
        if (key == IK_Joy6 && !bRepeat)
        {
            ShowAdjacentPersonaScreen(+1);
            return true;
        }
    }

    // ---- D-pad → active controller's HandleDPad ----
    // Note: ControllerRootWindow extends Window (via DeusExRootWindow), NOT
    // Console. In Window/ExtensionObject scope the D-pad slots are named
    // IK_JoyPovUp..Right (0xF0-0xF3), NOT IK_UnknownF0..F3 (which only
    // applies in Console-scope where the stale EInputKey copy lives).

    dx = 0; dy = 0;
    if      (key == IK_JoyPovUp)    dy = -1;
    else if (key == IK_JoyPovDown)  dy = +1;
    else if (key == IK_JoyPovLeft)  dx = -1;
    else if (key == IK_JoyPovRight) dx = +1;

    if ((dx != 0 || dy != 0) && activeNav != None)
    {
        // bRepeat policy: list/scroll screens accept repeats (bAllowRepeat=true);
        // grid screens (Inventory, Augs) reject them (bAllowRepeat=false).
        if (bRepeat && !activeNav.bAllowRepeat)
            return true;   // consume the repeat but don't act on it
        if (activeNav.HandleDPad(dx, dy))
            return true;
    }

    // ---- A/X/Y/R-stick-click → active controller's HandleActivate ----
    // HandleActivate takes byte; EInputKey auto-coerces to byte in UE1.
    // LB/RB (Joy5/Joy6) also dispatch here, but only when GetTopWindow
    // is not a persona screen — the persona-screen LB/RB tab block
    // above runs first and consumes those keys for persona-tab cycling.
    // Network-terminal pane cycling uses Joy5/Joy6 via HandleActivate;
    // existing controllers consume them as no-ops (HandleActivate
    // returns true for unrecognised bytes).

    // IK_Joy9 (L-stick click) is also dispatched: the inventory screen
    // binds it to "change ammo". In gameplay it is crouch (consumed in
    // ControllerConsole, where activeNav is None), so this is inert there;
    // other nav controllers consume it as a no-op.
    if (key == IK_Joy1 || key == IK_Joy3 || key == IK_Joy4 || key == IK_Joy10
        || key == IK_Joy5 || key == IK_Joy6 || key == IK_Joy9)
    {
        if (!bRepeat && activeNav != None && activeNav.HandleActivate(bkey))
            return true;
    }

    superResult = Super.VirtualKeyPressed(key, bRepeat);
    class'DXControllerDebug'.static.NavLog(
        "DXC-VKP key=" $ string(bkey) $ " unmatched, Super returned="
        $ string(superResult));
    return superResult;
}

// Next / Back Page of Revision's HDTP and Revision Settings pages. Their own code closes the page
// and only then asks for the next one, through a variable of the closed page, already freed: the
// game could crash (General protection fault), with the mouse or the gamepad. Same steps, but run
// from this window, which stays. Called by the gamepad (OptionsNavController) and by the pages
// themselves (DXCMenuScreenHDTP...). False if the screen is not one of them.
function bool TurnRevisionPage(Window w, bool bNext)
{
    local MenuUIScreenWindow s;
    local Class<DeusExBaseWindow> page;

    s = MenuUIScreenWindow(w);
    if ((s == None) || (s != GetTopWindow()))
        return false;

    // Pages 3 to 5 are subclasses of the first one, Revision's page 2 too: they come first.
    if (s.IsA('MenuScreenHDTPPage2'))
        page = PickPage(bNext, Class'DeusEx.MenuScreenHDTPPage3', Class'DeusEx.MenuScreenHDTP');
    else if (s.IsA('MenuScreenHDTPPage3'))
        page = PickPage(bNext, Class'DeusEx.MenuScreenHDTPPage4', Class'DeusEx.MenuScreenHDTPPage2');
    else if (s.IsA('MenuScreenHDTPPage4'))
        page = PickPage(bNext, Class'DeusEx.MenuScreenHDTPPage5', Class'DeusEx.MenuScreenHDTPPage3');
    else if (s.IsA('MenuScreenHDTPPage5'))
        page = PickPage(bNext, Class'DeusEx.MenuScreenHDTPPage6', Class'DeusEx.MenuScreenHDTPPage4');
    else if (s.IsA('MenuScreenHDTPPage6'))
        page = PickPage(bNext, Class'DeusEx.MenuScreenHDTP', Class'DeusEx.MenuScreenHDTPPage5');
    else if (s.IsA('MenuScreenHDTP'))
        page = PickPage(bNext, Class'DeusEx.MenuScreenHDTPPage2', Class'DeusEx.MenuScreenHDTPPage6');
    else if (s.IsA('RevMenuScreenRevision'))
        page = PickPage(bNext, Class'Revision.RevMenuScreenRevisionPage2', Class'Revision.RevMenuScreenRevision');
    else
        return false;

    s.SaveSettings();
    PopWindow();        // s is gone from here on
    InvokeMenuScreen(page);
    return true;
}

function Class<DeusExBaseWindow> PickPage(bool bNext, Class<DeusExBaseWindow> nextPage, Class<DeusExBaseWindow> backPage)
{
    if (bNext)
        return nextPage;
    return backPage;
}

// Presses the OK button of the screen on top. False if it has none.
function bool PressOKButton()
{
    local MenuUIScreenWindow s;
    local int i, action;

    s = MenuUIScreenWindow(GetTopWindow());
    if (s == None)
        return false;
    // Keyboard / Mouse, waiting for the key to assign.
    if ((MenuScreenCustomizeKeys(s) != None) && MenuScreenCustomizeKeys(s).bWaitingForInput)
        return true;
    for (i = 0; i < ArrayCount(s.actionButtons); i++)
    {
        action = s.actionButtons[i].action;
        if ((action == 1) && (s.actionButtons[i].btn != None))     // MenuUIWindow's AB_OK
        {
            if (s.actionButtons[i].btn.bIsSensitive)
                s.actionButtons[i].btn.PressButton();
            return true;
        }
    }
    return false;
}

function int FindPersonaScreenIndex(Class<PersonaScreenBaseWindow> c)
{
    local int i;
    if (c == None)
        return -1;
    for (i = 0; i < ArrayCount(PersonaScreens); i++)
    {
        if (PersonaScreens[i] == c)
            return i;
    }
    // Revision port: accept Revision's subclasses of the persona tabs, but not the
    // medbot screens (themselves persona-screen subclasses, not valid tab targets).
    if (ClassIsChildOf(c, Class'DeusEx.HUDMedBotAddAugsScreen')
        || ClassIsChildOf(c, Class'DeusEx.HUDMedBotHealthScreen'))
        return -1;
    for (i = 0; i < ArrayCount(PersonaScreens); i++)
    {
        if (ClassIsChildOf(c, PersonaScreens[i]))
            return i;
    }
    return -1;
}

// Revision port: true in the HumanRev gameplay style. Its classes do not exist
// in the other styles, so they can only be tested by name.
function bool IsHumanRev()
{
    local DeusExPlayer p;

    p = DeusExPlayer(parentPawn);
    return p != None && p.AugmentationSystem != None
        && p.AugmentationSystem.IsA('HRAugmentationManager');
}

function ShowAdjacentPersonaScreen(int direction)
{
    local PersonaScreenBaseWindow top;
    local int idx;

    top = PersonaScreenBaseWindow(GetTopWindow());
    if (top == None)
        return;

    // Revision port: the medical bot has its own two tabs (Health and
    // Augmentations). Press the other one's button, like a mouse click; with
    // two tabs, LB and RB do the same thing.
    if (HUDMedBotHealthScreen(top) != None || HUDMedBotAddAugsScreen(top) != None)
    {
        if (activeNav != None && activeNav.screen == top)
            activeNav.SwitchMedBotTab();
        return;
    }

    idx = FindPersonaScreenIndex(top.Class);
    if (idx < 0)
        return;

    // UScript's % keeps the sign of the dividend, so add ArrayCount
    // before the modulus to handle direction = -1 cleanly.
    idx = (idx + direction + ArrayCount(PersonaScreens)) % ArrayCount(PersonaScreens);
    // Revision port: the HumanRev style has no Skills tab.
    if (PersonaScreens[idx] == Class'DeusEx.PersonaScreenSkills' && IsHumanRev())
        idx = (idx + direction + ArrayCount(PersonaScreens)) % ArrayCount(PersonaScreens);

    // Mirror PersonaNavBarWindow.ButtonActivated: persist current screen
    // state, then invoke the next one. InvokeUIScreen pops the existing
    // screen when the new one can't stack on top, which is what we want
    // for tabbing.
    top.SaveSettings();
    InvokeUIScreen(PersonaScreens[idx]);
}

// True if any DeusExBaseWindow is currently a direct child of the root.
// Matches both PushWindow-managed screens (persona, main menu) AND
// NewChild-only windows (conversations via ConPlay.PlayerEnterConversation,
// computer/datacube terminals, etc.). GetTopWindow() only sees the
// PushWindow stack, so it misses conversations entirely.
//
// Same predicate DescendantAdded uses to fire the radial cancel-on-UI-
// takeover; factored here so wheel-open gating and cancel logic agree.
function bool IsAnyUIForeground()
{
    local Window c;

    c = GetTopChild();
    while (c != None)
    {
        if (DeusExBaseWindow(c) != None)
            return true;
        c = c.GetLowerSibling();
    }
    return false;
}

// Revision 2.0 turns its new maps on by itself, even in the middle of a game, while its own menu says
// to change maps only before a new one. Put the Revision 1 maps back, once: after that, Map Type is
// left as the player sets it. Nothing to do with the original maps, or before Revision 2.0.
function KeepFirstMaps(Window topScreen)
{
    local RevJCDentonMale p;
    local RevMenuUICommandMessageBoxWindow box;
    local string paths, fixed, entry;
    local int i;

    p = RevJCDentonMale(parentPawn);
    if (p == None)
        return;
    if (!Class'GameplaySettings'.Default.MapsChecked && (p.CurrentUpgradeVersionMajor >= 2))
    {
        Class'GameplaySettings'.Default.MapsChecked = True;
        Class'GameplaySettings'.static.StaticSaveConfig();
        paths = p.ConsoleCommand("GET System Paths");
        entry = "\"..\\EchelonMaps\\*.dx\"";
        i = InStr(paths, entry);
        if (i != -1)
        {
            fixed = Left(paths, i);
            paths = Mid(paths, i + Len(entry));
            if (Left(paths, 1) == ",")
                paths = Mid(paths, 1);
            else if (Right(fixed, 1) == ",")
                fixed = Left(fixed, Len(fixed) - 1);
            paths = fixed $ paths;
            // Written back with two backslashes for one, like Revision's own menu.
            fixed = "";
            for (i = InStr(paths, "\\"); i != -1; i = InStr(paths, "\\"))
            {
                fixed = fixed $ Left(paths, i) $ "\\\\";
                paths = Mid(paths, i + 1);
            }
            fixed = fixed $ paths;
            p.ConsoleCommand("SET LaunchSystem Paths" @ fixed);
            p.ConsoleCommand("SET System Paths" @ fixed);
            p.ConsoleCommand("SET RevJCDentonMale bEchelonMessageDone True");
            bMapsRestart = True;
            Log("DXC-MAPS back to Revision 1");
        }
    }
    // Revision's own message, when it has just been updated, restarts the game too: one is enough.
    if (bMapsRestart && (DXCMenuMain(topScreen) != None))
    {
        bMapsRestart = False;
        box = RevMenuUICommandMessageBoxWindow(CustomMessageBox(Class'RevMenuUICommandMessageBoxWindow',
            MapsTitle, MapsText, 1, False, None, True));
        if (box != None)
        {
            box.ConsoleCommands[0] = "RELAUNCH -NEWWINDOW";
            box.SetNotifyWindow(box);
        }
    }
}

// Revision: its Restart messages (gameplay style, maps...) start the new game before the old
// one has closed Revision.log, so the new one could not open it and had no log at all. Give
// it a file of its own: three names in turn, never the one still in use.
function KeepLogOnRestart(Window topScreen)
{
    local RevMenuUICommandMessageBoxWindow box;
    local RFMenuUICommandMessageBoxWindow boxRF;
    local int i;

    box = RevMenuUICommandMessageBoxWindow(topScreen);
    if (box != None)
        for (i = 0; i < ArrayCount(box.ConsoleCommands); i++)
            if (box.ConsoleCommands[i] == "RELAUNCH -NEWWINDOW")
                box.ConsoleCommands[i] = NextRestartCommand();
    // Map Type alone, and New Vision: the same box, but another class.
    boxRF = RFMenuUICommandMessageBoxWindow(topScreen);
    if (boxRF != None)
        for (i = 0; i < ArrayCount(boxRF.ConsoleCommands); i++)
            if (boxRF.ConsoleCommands[i] == "RELAUNCH -NEWWINDOW")
                boxRF.ConsoleCommands[i] = NextRestartCommand();
}

function string NextRestartCommand()
{
    Class'GameplaySettings'.Default.RestartLog = (Class'GameplaySettings'.Default.RestartLog % 3) + 1;
    Class'GameplaySettings'.static.StaticSaveConfig();
    return "RELAUNCH -NEWWINDOW LOG=Revision-restart" $ Class'GameplaySettings'.Default.RestartLog $ ".log";
}

// Revision: on the HDTP pages, with Global on None or All, the game ignores all the other
// rows, but they still showed their own values: True everywhere with Global on None. Show what
// applies and grey them out. Their own values are kept, and come back with Custom.
function SyncHDTPRows(Window topScreen)
{
    local Human p;
    local Window c;
    local MenuChoiceHDTP row;
    local string shown;
    local bool bOwn;

    p = Human(parentPawn);
    if ((p == None) || (topScreen == None))
        return;
    // Pages 3 to 5 are subclasses of the first one.
    if (!topScreen.IsA('MenuScreenHDTP') && !topScreen.IsA('MenuScreenHDTPPage2') && !topScreen.IsA('MenuScreenHDTPPage6'))
        return;
    if (MenuUIScreenWindow(topScreen).winClient == None)
        return;

    bOwn = (p.bHDTP_ALL == 0);
    shown = string(p.bHDTP_ALL > 0);
    for (c = MenuUIScreenWindow(topScreen).winClient.GetBottomChild(); c != None; c = c.GetHigherSibling())
    {
        row = MenuChoiceHDTP(c);
        if ((row == None) || (row.btnInfo == None) || (row.btnAction == None) || (row.actionText == "Global"))
            continue;
        if (row.bIsSensitive != bOwn)
        {
            row.SetSensitivity(bOwn);
            row.btnAction.SetSensitivity(bOwn);
            if (bOwn)
                row.UpdateInfoButton();
        }
        if (!bOwn && (row.btnInfo.buttonText != shown))
            row.btnInfo.SetButtonText(shown);
    }
}

// --- Sniper zoom levels (Revision port, GameplaySettings, off by default) ----
// The zoom is the weapon's ScopeFOV, read by the game each time the scope opens
// (and after a reload or a menu). It is not kept on level changes, so it is
// checked every frame. Aiming speed follows the zoom by itself (PlayerInput).

// The sniper rifle or the LAW in hand (both have their own scope), None otherwise.
function DeusExWeapon GetSniperRifle()
{
    local DeusExPlayer p;

    p = DeusExPlayer(parentPawn);
    if ((p == None) || (p.Weapon == None) || (!p.Weapon.IsA('WeaponRifle') && !p.Weapon.IsA('WeaponLAW')))
        return None;
    return DeusExWeapon(p.Weapon);
}

// Still true under a menu: the view is only hidden.
function bool IsUsingBinoculars()
{
    return (scopeView != None) && scopeView.bViewVisible && scopeView.bBinocs;
}

// The binoculars have no property for their zoom: they always open the view with 20.
// Level 1 is that zoom, 2 and 3 go about twice / three times closer.
function SyncBinocularZoom()
{
    local int newFOV;

    newFOV = 20;
    if (Class'GameplaySettings'.Default.ScopeZoomLevels)
    {
        if (scopeZoomLevel == 2)
            newFOV = 10;
        else if (scopeZoomLevel >= 3)
            newFOV = 7;
    }
    if (scopeView.desiredFOV == newFOV)
        return;
    if (IsAnyUIForeground())
        scopeView.desiredFOV = newFOV;      // applied when the view comes back
    else
        scopeView.ActivateView(newFOV, True, False);
}

// The zoom BioMod and Shifter give to the Targeting augmentation (same formula as
// DeusExWeapon.RefreshScopeDisplay there), 0 or less when it is off.
function int GetTargetingAugFOV()
{
    local DeusExPlayer p;

    p = DeusExPlayer(parentPawn);
    if ((p == None) || (p.AugmentationSystem == None))
        return 0;
    return Int(30.0 + (100.0 * p.AugmentationSystem.GetAugLevelValue(Class'AugTarget')));
}

function SyncScopeZoom()
{
    local DeusExWeapon w;
    local int newFOV;

    if (IsUsingBinoculars())
    {
        SyncBinocularZoom();
        return;
    }

    w = GetSniperRifle();

    // Each aim starts at the weakest level; a reload while aiming keeps it.
    if ((w == None) || (!w.bZoomed && !w.bWasZoomed && !w.IsInState('Reload')))
        scopeZoomLevel = 1;

    if (w != None)
    {
        // Level 3 is the game's own zoom, 2 and 1 show twice / three times more.
        newFOV = w.Default.ScopeFOV;
        if (Class'GameplaySettings'.Default.ScopeZoomLevels)
        {
            newFOV = newFOV * (4 - Clamp(scopeZoomLevel, 1, 3));
            // BioMod and Shifter: with this exact value the scope is taken for the
            // Targeting augmentation's zoom, and its lens is not drawn.
            if (newFOV == GetTargetingAugFOV())
                newFOV++;
        }

        // BioMod and Shifter: with the Targeting augmentation on, the scope opens with the
        // augmentation's zoom when it is the stronger one, not with ScopeFOV.
        if ((w.ScopeFOV != newFOV) || (Class'GameplaySettings'.Default.ScopeZoomLevels && w.bZoomed
            && (scopeView != None) && scopeView.bViewVisible && !scopeView.bBinocs && (scopeView.desiredFOV != newFOV)))
        {
            w.ScopeFOV = newFOV;
            if (w.bZoomed && (scopeView != None) && scopeView.bViewVisible && !scopeView.bBinocs)
            {
                if (IsAnyUIForeground())
                    scopeView.desiredFOV = newFOV;      // applied when the scope comes back
                else
                    scopeView.ActivateView(newFOV, False, False);
            }
        }
    }
}

function bool IsScopeZoomActive()
{
    local DeusExWeapon w;

    if (!Class'GameplaySettings'.Default.ScopeZoomLevels)
        return False;
    if (IsUsingBinoculars())
        return !IsAnyUIForeground();
    w = GetSniperRifle();
    return (w != None) && w.bZoomed && !IsAnyUIForeground();
}

// step: +1 zooms in, -1 zooms out.
function StepScopeZoom(int step)
{
    scopeZoomLevel = Clamp(scopeZoomLevel + step, 1, 3);
    SyncScopeZoom();
}

// Revision port: DeusExRootWindow.ClearWindowStack only decrements winCount when
// the top entry is not None, so a None left on the stack makes it loop forever
// (seen as "Runaway loop detected" when quitting from the main menu). Same job,
// but None entries are skipped, and logged so their origin can be traced.
function ClearWindowStack()
{
    while (winCount > 0)
    {
        if (winStack[winCount - 1] != None)
            winStack[winCount - 1].Destroy();
        else
            Log("DXC-NAV ClearWindowStack: None entry at index " $ string(winCount - 1));
        winStack[winCount - 1] = None;
        winCount--;
    }
    UnPauseGame();
}

// Revision port: swap in our own subclasses of a few Revision windows, after
// Revision's own swaps (RevRootWindow/RFRootWindow.MutateNewChild).
event MutateNewChild(Window NewParent, out Class<Window> DesignatedClass)
{
    Super.MutateNewChild(NewParent, DesignatedClass);
    if (DesignatedClass == Class'RF.RFConWindowActive')
        DesignatedClass = Class'DXCConWindowActive';
    else if (DesignatedClass == Class'Revision.RevMenuSettings')
        DesignatedClass = Class'DXCMenuSettings';
    else if (DesignatedClass == Class'Revision.RevHUD')
        DesignatedClass = Class'DXCHUD';
    else if (DesignatedClass == Class'DeusEx.HUDInfoLinkDisplay')
        DesignatedClass = Class'DXCHUDInfoLinkDisplay';
    else if (DesignatedClass == Class'Revision.RevHUDRadarDisplay')
        DesignatedClass = Class'DXCHUDRadarDisplay';
    else if (DesignatedClass == Class'Revision.RevAugmentationDisplayWindow')
        DesignatedClass = Class'DXCAugmentationDisplayWindow';
    else if (DesignatedClass == Class'Revision.RevMenuModifiers')
        DesignatedClass = Class'DXCMenuModifiers';
    else if (DesignatedClass == Class'Revision.RevMenuScreenLayD')
        DesignatedClass = Class'DXCMenuScreenLayD';
    // Revision bug fix: its mouse sensitivity reset gave 8 instead of 3.
    else if (DesignatedClass == Class'RF.RFMenuChoice_MouseSensitivity')
        DesignatedClass = Class'DXCMenuChoice_MouseSensitivity';
    // Brightness: quick presses of the D-pad were lost.
    else if (DesignatedClass == Class'RF.RFMenuChoice_AdjustBrightness')
        DesignatedClass = Class'DXCMenuChoice_AdjustBrightness';
    // Revision bug fix: Wave Select's Restore Defaults and Cancel did nothing.
    else if (DesignatedClass == Class'Revision.RevMenuChoice_SurvivalStart')
        DesignatedClass = Class'DXCMenuChoice_SurvivalStart';
    // Revision bug fix: Gameplay Style and Map Type changed together, one was lost.
    else if (DesignatedClass == Class'Revision.RevMenuChoice_GameplayMode')
        DesignatedClass = Class'DXCMenuChoice_GameplayMode';
    else if (DesignatedClass == Class'Revision.RevMenuChoice_Maps')
        DesignatedClass = Class'DXCMenuChoice_Maps';

    // The bigger inventory (GameplaySettings.BigBag): screen, background and items.
    if ((DXCPlayer(parentPawn) != None) && DXCPlayer(parentPawn).IsBigBag())
    {
        if (DesignatedClass == Class'Revision.RevPersonaScreenInventory')
            DesignatedClass = Class'DXCPersonaScreenInventory';
        else if (DesignatedClass == Class'DeusEx.PersonaInventoryItemButton')
            DesignatedClass = Class'DXCInventoryItemButton';
        else if ((DesignatedClass == Class'DeusEx.PersonaClientWindow') && (DXCPersonaScreenInventory(NewParent) != None))
            DesignatedClass = Class'DXCInventoryClientWindow';
    }

    // Help texts of more than two lines were cut.
    if (DesignatedClass == Class'DeusEx.MenuUIHelpWindow')
        DesignatedClass = Class'DXCMenuUIHelpWindow';

    // The mod's version, below Revision's.
    if (DesignatedClass == Class'Revision.RevMenuMain')
        DesignatedClass = Class'DXCMenuMain';

    // Revision bug fix: these two buttons could crash the game.
    if (DesignatedClass == Class'Revision.RevMenuChoice_ItemRefusal')
        DesignatedClass = Class'DXCMenuChoice_ItemRefusal';
    else if (DesignatedClass == Class'Revision.RevMenuChoice_LayD')
        DesignatedClass = Class'DXCMenuChoice_LayD';

    // Revision bug fix: changing page could crash the game.
    if (DesignatedClass == Class'DeusEx.MenuScreenHDTP')
        DesignatedClass = Class'DXCMenuScreenHDTP';
    else if (DesignatedClass == Class'DeusEx.MenuScreenHDTPPage2')
        DesignatedClass = Class'DXCMenuScreenHDTPPage2';
    else if (DesignatedClass == Class'DeusEx.MenuScreenHDTPPage3')
        DesignatedClass = Class'DXCMenuScreenHDTPPage3';
    else if (DesignatedClass == Class'DeusEx.MenuScreenHDTPPage4')
        DesignatedClass = Class'DXCMenuScreenHDTPPage4';
    else if (DesignatedClass == Class'DeusEx.MenuScreenHDTPPage5')
        DesignatedClass = Class'DXCMenuScreenHDTPPage5';
    else if (DesignatedClass == Class'DeusEx.MenuScreenHDTPPage6')
        DesignatedClass = Class'DXCMenuScreenHDTPPage6';
    else if (DesignatedClass == Class'Revision.RevMenuScreenRevision')
        DesignatedClass = Class'DXCMenuScreenRevision';
    else if (DesignatedClass == Class'Revision.RevMenuScreenRevisionPage2')
        DesignatedClass = Class'DXCMenuScreenRevisionPage2';

    // Revision bug fix: Weather Effects always showed Off in a translated game.
    if (DesignatedClass == Class'Revision.RevMenuChoice_Weather')
        DesignatedClass = Class'DXCMenuChoice_Weather';

    // Its French name was wrong.
    if (DesignatedClass == Class'DeusEx.MenuChoice_HeadBob')
        DesignatedClass = Class'DXCMenuChoice_HeadBob';

    // Mistakes in the translated dialogues.
    if (DesignatedClass == Class'DeusEx.HUDConWindowFirst')
        DesignatedClass = Class'DXCHUDConWindowFirst';

    // Restore Defaults did nothing on these rows, or not the right thing.
    if (DesignatedClass == Class'DeusEx.MenuChoice_AlwaysRun')
        DesignatedClass = Class'DXCMenuChoice_AlwaysRun';
    else if (DesignatedClass == Class'DeusEx.MenuChoice_ToggleCrouch')
        DesignatedClass = Class'DXCMenuChoice_ToggleCrouch';
    else if (DesignatedClass == Class'DeusEx.MenuChoice_InvertMouse')
        DesignatedClass = Class'DXCMenuChoice_InvertMouse';
    else if (DesignatedClass == Class'Revision.RevMenuChoice_Handedness')
        DesignatedClass = Class'DXCMenuChoice_Handedness';
    else if (DesignatedClass == Class'Revision.RevMenuChoice_SpydroneView')
        DesignatedClass = Class'DXCMenuChoice_SpydroneView';
    else if (DesignatedClass == Class'RF.RFMenuChoice_AlternativeKeypad')
        DesignatedClass = Class'DXCMenuChoice_AlternativeKeypad';
    else if (DesignatedClass == Class'RF.RFMenuChoice_EUTimeStamps')
        DesignatedClass = Class'DXCMenuChoice_EUTimeStamps';
    else if (DesignatedClass == Class'RF.RFMenuChoice_UIScaling')
        DesignatedClass = Class'DXCMenuChoice_UIScaling';
    else if (DesignatedClass == Class'RF.RFMenuChoice_NewVision')
        DesignatedClass = Class'DXCMenuChoice_NewVision';
    else if (DesignatedClass == Class'RF.RFMenuChoice_FOV')
        DesignatedClass = Class'DXCMenuChoice_FOV';
    else if (DesignatedClass == Class'Revision.RevMenuChoice_Soundtrack')
        DesignatedClass = Class'DXCMenuChoice_Soundtrack';
    else if (DesignatedClass == Class'Revision.RevMenuScreenOptions')
        DesignatedClass = Class'DXCMenuScreenOptions';
}

function ControllerConsole GetControllerConsole()
{
    local PlayerPawn pp;
    pp = parentPawn;
    if (pp != None && pp.Player != None)
        return ControllerConsole(pp.Player.Console);
    return None;
}

defaultproperties
{
    PersonaScreens(0)=Class'DeusEx.PersonaScreenInventory'
    PersonaScreens(1)=Class'DeusEx.PersonaScreenHealth'
    PersonaScreens(2)=Class'DeusEx.PersonaScreenAugmentations'
    PersonaScreens(3)=Class'DeusEx.PersonaScreenSkills'
    PersonaScreens(4)=Class'DeusEx.PersonaScreenGoals'
    PersonaScreens(5)=Class'DeusEx.PersonaScreenConversations'
    PersonaScreens(6)=Class'DeusEx.PersonaScreenImages'
    PersonaScreens(7)=Class'DeusEx.PersonaScreenLogs'
    MapsTitle="Maps"
    MapsText="DXController: back to the Revision 1 maps. The new ones can be chosen in Settings, Game Options, Map Type. The game will now restart."
}
