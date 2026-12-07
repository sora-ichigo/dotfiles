{ config, lib, pkgs, ... }:

{
  home.file.".codex/AGENTS.md".source = ../../config/agents/AGENTS.md;
  home.file.".agents/skills".source = ../../config/agents/skills;

  home.activation.codexConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dir="${config.home.homeDirectory}/.codex"
    dst="$dir/config.toml"
    tmp="$(mktemp)"
    cat ${../../config/.codex/config.toml} > "$tmp"
    if [ -f "$dst" ]; then
      ${pkgs.gawk}/bin/awk '/^\[/ { keep = ($0 ~ /^\[(projects\.|tui[].]|notice[].])/); if (keep) print "" } keep && NF' "$dst" >> "$tmp"
    fi
    run install -d "$dir"
    run install -m 600 "$tmp" "$dst"
    rm -f "$tmp"
  '';
}
