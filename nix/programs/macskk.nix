{ config, lib, pkgs, ... }:

let
  skkJisyoMozc = pkgs.runCommand "skk-jisyo-mozc-${pkgs.mozc.version}" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    mkdir -p $out/share/skk
    python3 -I ${./macskk/mozc2skk.py} $out/share/skk/SKK-JISYO.mozc ${pkgs.mozc.src}/src/data/dictionary_oss/dictionary*.txt
  '';
  dictionaries = [
    "${pkgs.skkDictionaries.l}/share/skk/SKK-JISYO.L"
    "${skkJisyoMozc}/share/skk/SKK-JISYO.mozc"
  ];
  privateDictionary = "${config.home.homeDirectory}/ghq/github.com/sora-ichigo/skk-dict/SKK-JISYO.private";
in
{
  config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    home.activation.macskkDictionaries = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      container="${config.home.homeDirectory}/Library/Containers/net.mtgto.inputmethod.macSKK/Data"
      if [ -d "$container" ]; then
        dir="$container/Documents/Dictionaries"
        installDictionary() {
          dst="$dir/$(basename "$1")"
          if ! cmp -s "$1" "$dst" 2>/dev/null; then
            if ! run install -d "$dir" 2>/dev/null || ! run install -m 644 "$1" "$dst" 2>/dev/null; then
              warnEcho "Could not write to the macSKK container. Grant Full Disk Access to your terminal, or copy $1 into $dir from Finder."
            fi
          fi
        }
        for src in ${lib.escapeShellArgs dictionaries}; do
          installDictionary "$src"
        done
        private=${lib.escapeShellArg privateDictionary}
        if [ -f "$private" ]; then
          converted="${config.xdg.cacheHome}/macskk/$(basename "$private")"
          run install -d "$(dirname "$converted")"
          if /usr/bin/iconv -f UTF-8 -t EUC-JP "$private" > "$converted"; then
            installDictionary "$converted"
          else
            warnEcho "Could not convert $private to EUC-JP"
          fi
        else
          verboseEcho "Private SKK dictionary not found; skipping"
        fi
      else
        verboseEcho "macSKK container not found; skipping dictionary install"
      fi
    '';
  };
}
