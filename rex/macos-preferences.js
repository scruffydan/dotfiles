// Run with macOS osascript. Set individual preferences so other Rex settings survive.
ObjC.import("Foundation");

function run() {
  const prefs = $.NSUserDefaults.alloc.initWithSuiteName("com.superlogical.rex");
  const settings = {
    // Classic with theme tint, following the system light/dark appearance.
    appearance: "system",
    interfaceStyle: "useTheme",
    tabStyle: "horizontal",
    sidebarPosition: "left",
    toolbarBehavior: "alwaysShow",
    paneDensity: "compact",
    showsPaneHeaders: false,
    paneHeaderVisibility: "onHover",
    showsActivePaneBorder: true,
    // Match tmux's active pane border: SubMonokai puts its yellow in ANSI green.
    activePaneBorderColor: "green",
    activePaneBorderOpacity: 1,
    activePaneBorderTransition: "move",
    inactivePaneFadeMode: "styling", // Surface in Rex Settings.
    // Approximates tmux's dimmed inactive background (#1D1E19 against #272822).
    inactivePaneSurfaceOpacity: 0.75,
    usesStandardInactiveWindowPaneStyles: false,
    sidebarTextPointSize: 15,
    preservesWindowWidthOnSidebarToggle: true,
    sidebarSwipe: "swipe",
    usesGestures: true,
    animationStyle: "snappy",

    lightThemeID: "merino-light",
    lightUsesExtendedThemePalette: true,
    darkUsesExtendedThemePalette: true,

    terminalFontName: "SauceCodePro Nerd Font Mono",
    terminalFontPointSize: 16,
    terminalSmoothScrolling: true,
    smoothResizeEnabled: true,
    terminalCopyOnSelect: true,
    terminalCopyAnimation: true,
    terminalSelectionRoundedCorners: true,
    cursorShadersEnabled: true,
    cursorShader: "warp",
    // Experimental; drop this once Quick Terminal leaves Experimental Features.
    // Record its Cmd-` global shortcut in Rex Settings: it has no preference key.
    "experiments.isQuickTerminalEnabled": true,
    // Drops from the top like Ghostty's did; Rex opens it on the mouse's display.
    quickTerminalPin: "top",
    quickTerminalPinWidthPercent: 80,
    quickTerminalPinHeightPercent: 50,
    quickTerminalToolbarBehavior: "onHover",
  };

  const data = prefs.dataForKey("Workspace.customThemes");
  if (data && !data.isNil()) {
    const json = $.NSString.alloc.initWithDataEncoding(data, $.NSUTF8StringEncoding);
    const themes = JSON.parse(ObjC.unwrap(json));
    const active = ObjC.unwrap(prefs.stringForKey("Workspace.darkThemeID"));
    const matches = themes.filter(theme => theme.name === "SubMonokai" && theme.appearance === "dark");
    const selected = matches.find(theme => theme.id === active) || matches[0];
    if (selected) settings.darkThemeID = selected.id;
  }

  for (const [key, value] of Object.entries(settings)) {
    prefs.setObjectForKey($(value), "Workspace." + key);
  }
  // Theme selection colors are represented by the absence of custom overrides.
  prefs.removeObjectForKey("Workspace.terminalSelectionForeground");
  prefs.removeObjectForKey("Workspace.terminalSelectionBackground");
  if (!prefs.synchronize) throw new Error("Could not save Rex preferences.");
  if (!settings.darkThemeID) {
    return "In Rex, use Import Theme File and select ~/dotfiles/submonokai/SubMonokai.ghostty.";
  }
}
