{ lib, pkgs, ... }:

{
  home.file.".config/rex/init.lua".source = ../../config/.config/rex/init.lua;

  targets.darwin.defaults."com.superlogical.rex" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    "Workspace.activityGrouping" = "priority";
    "Workspace.appearance" = "system";
    "Workspace.experiments.usesNewQuickSwitcher" = true;
    "Workspace.interfaceStyle" = "blendTheme";
    "Workspace.lightThemeID" = "merino-light";
    "Workspace.darkThemeID" = "abyssal-trench";
    "Workspace.paneDensity" = "compact";
    "Workspace.paneHeaderVisibility" = "never";
    "Workspace.sidebarPosition" = "left";
    "Workspace.sidebarShowsActivity" = false;
    "Workspace.tabBarEdge" = "top";
    "Workspace.tabIconCount" = 5;
    "Workspace.tabIconTintMode" = "off";
    "Workspace.tabStyle" = "vertical";
    "Workspace.toolbarBehavior" = "alwaysShow";
  };

  home.activation.reloadRex = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -x /opt/homebrew/bin/rex ]; then
      run /opt/homebrew/bin/rex config reload 2>/dev/null || true
    fi
  '';
}
