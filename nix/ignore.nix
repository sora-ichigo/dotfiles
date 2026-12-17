{ lib }:
file:
let
  lines = if builtins.pathExists file then lib.splitString "\n" (builtins.readFile file) else [ ];
  ignored = lib.filter (name: name != "") (map (line: lib.trim (builtins.head (lib.splitString "#" line))) lines);
in
builtins.filter (pkg: !(builtins.elem (lib.getName pkg) ignored))
