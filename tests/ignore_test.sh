#!/bin/bash
set -eu

cd "$(dirname "$0")/.."
repo=$(pwd -P)
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

absent() {
  ! grep -Fxq "$1" "$2"
}

brew_entries() {
  ruby -e '
    class FakeBundle
      attr_reader :entries
      def initialize
        @entries = []
      end
      def tap(*); end
      def brew(name, options = {})
        @entries << name
      end
      def cask(name, options = {})
        @entries << name
      end
    end
    jamf = "/usr/local/jamf/bin/jamf"
    exist = File.method(:exist?)
    File.define_singleton_method(:exist?) { |path| path == jamf || exist.call(path) }
    bundle = FakeBundle.new
    bundle.instance_eval(File.read(ARGV[0]), ARGV[0])
    puts bundle.entries
  ' "$1/Brewfile"
}

nix_packages() {
  DOTFILES_DIR="$1" nix eval --impure --raw "path:$repo/nix#homeConfigurations.default.config.home.packages" \
    --apply 'pkgs: builtins.concatStringsSep "\n" (map (pkg: (builtins.parseDrvName pkg.name).name) pkgs)'
}

mkdir -p "$workdir/none" "$workdir/ignored"
cp Brewfile "$workdir/none/"
cp Brewfile "$workdir/ignored/"
cat >"$workdir/ignored/packages.ignore" <<'IGNORE'
# comment
android-tools
  android-studio  # trailing comment

aerospace
gh
IGNORE

brew_entries "$workdir/none" >"$workdir/brew-none"
brew_entries "$workdir/ignored" >"$workdir/brew-ignored"
for name in android-studio nikitabobko/tap/aerospace gh; do
  grep -Fxq "$name" "$workdir/brew-none"
  absent "$name" "$workdir/brew-ignored"
done
grep -Fxq google-chrome "$workdir/brew-none"
grep -Fxq slack "$workdir/brew-none"
grep -Fxq 1password "$workdir/brew-ignored"
test "$(wc -l <"$workdir/brew-ignored")" -eq "$(($(wc -l <"$workdir/brew-none") - 3))"

if command -v nix >/dev/null; then
  export NIX_CONFIG="${NIX_CONFIG:-}"$'\n''extra-experimental-features = nix-command flakes'$'\n''warn-dirty = false'
  nix_packages "$workdir/none" >"$workdir/nix-none"
  nix_packages "$workdir/ignored" >"$workdir/nix-ignored"
  grep -Fxq android-tools "$workdir/nix-none"
  absent android-tools "$workdir/nix-ignored"
  grep -Fxq ripgrep "$workdir/nix-ignored"
  test "$(wc -l <"$workdir/nix-ignored")" -eq "$(($(wc -l <"$workdir/nix-none") - 1))"
fi

mkdir -p "$workdir/make/bin"
cp Makefile packages.ignore.sample "$workdir/make/"
printf '#!/bin/bash\n' >"$workdir/make/install.sh"
printf '#!/bin/bash\n' >"$workdir/make/bin/brew"
chmod +x "$workdir/make/install.sh" "$workdir/make/bin/brew"
PATH="$workdir/make/bin:$PATH" make -s -C "$workdir/make" brew
cmp packages.ignore.sample "$workdir/make/packages.ignore"
printf 'slack\n' >"$workdir/make/packages.ignore"
make -s -C "$workdir/make" nix
test "$(cat "$workdir/make/packages.ignore")" = slack
rm "$workdir/make/packages.ignore"
make -s -C "$workdir/make" nix
cmp packages.ignore.sample "$workdir/make/packages.ignore"
