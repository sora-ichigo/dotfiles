{ lib, pkgs, ... }:

{
  config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    targets.darwin.defaults."com.google.Chrome".NSUserKeyEquivalents = {
      "垂直タブを閉じる" = "~^b";
      "Collapse Vertical Tabs" = "~^b";
    };
  };
}
