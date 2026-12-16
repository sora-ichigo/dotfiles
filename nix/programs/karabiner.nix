{ config, dotfilesDirectory, lib, pkgs, ... }:

{
  config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    home.file.".config/karabiner".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfilesDirectory}/config/.config/karabiner";

    home.activation.reloadKarabiner = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      service="gui/$(id -u)/org.pqrs.service.agent.Karabiner-Console-User-Server"
      if /bin/launchctl print "$service" >/dev/null 2>&1; then
        run /bin/launchctl kickstart -k "$service" || echo "Could not restart Karabiner-Elements." >&2
      fi
    '';
  };
}
