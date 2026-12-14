{ lib, ... }:

{
  home.file.".config/rex/init.lua".source = ../../config/.config/rex/init.lua;
  home.file.".config/rex/open_repo.sh".source = ../../config/.config/rex/open_repo.sh;

  home.activation.reloadRex = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -x /opt/homebrew/bin/rex ]; then
      run /opt/homebrew/bin/rex config reload 2>/dev/null || true
    fi
  '';
}
