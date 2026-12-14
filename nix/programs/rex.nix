{ lib, ... }:

{
  home.file.".config/rex/init.lua".source = ../../config/.config/rex/init.lua;

  home.activation.reloadRex = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -x /opt/homebrew/bin/rex ]; then
      run /opt/homebrew/bin/rex config reload 2>/dev/null || true
    fi
  '';
}
