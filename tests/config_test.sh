#!/bin/bash
set -eu

cd "$(dirname "$0")/.."
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
export TEST_DIR="$workdir"
export HOME="$workdir/test home"
export USER=dotfiles-test
export PATH="$workdir/bin:/usr/bin:/bin"
mkdir -p "$workdir/checkout/nix" "$workdir/bin" "$HOME/.config/nix"
cp install.sh "$workdir/checkout/"
cp nix/flake.nix "$workdir/original-flake.nix"
cp nix/flake.nix "$workdir/checkout/nix/flake.nix"
printf 'existing flake backup\n' >"$workdir/checkout/nix/flake.nix.bak"
printf 'keep-outputs = true\n' >"$HOME/.config/nix/nix.conf"
export NIX_CONFIG='warn-dirty = false'

cat >"$workdir/bin/nix" <<'EOF'
#!/bin/bash
set -eu
[[ "$PWD" == "$(cd "$TEST_DIR/checkout/nix" && pwd -P)" ]]
[[ "$DOTFILES_DIR" == "$(cd "$TEST_DIR/checkout" && pwd -P)" ]]
[[ "$*" == 'run --inputs-from . home-manager -- switch --impure -b backup --flake .#default' ]]
[[ "$USER" == dotfiles-test ]]
grep -Fxq 'warn-dirty = false' <<<"$NIX_CONFIG"
grep -Fxq 'extra-experimental-features = nix-command flakes' <<<"$NIX_CONFIG"
cmp "$TEST_DIR/original-flake.nix" flake.nix
exit "${NIX_EXIT:-0}"
EOF
chmod +x "$workdir/bin/nix"

bash "$workdir/checkout/install.sh" >/dev/null
if NIX_EXIT=42 bash "$workdir/checkout/install.sh" >/dev/null; then
  exit 1
else
  test "$?" -eq 42
fi
cmp "$workdir/original-flake.nix" "$workdir/checkout/nix/flake.nix"
grep -Fxq 'existing flake backup' "$workdir/checkout/nix/flake.nix.bak"
test "$(cat "$HOME/.config/nix/nix.conf")" = 'keep-outputs = true'

mkdir -p "$HOME/google-cloud-sdk" "$HOME/.dart-cli-completion"
cat >"$workdir/bin/gh" <<'EOF'
#!/bin/bash
printf 'gh %s\n' "$*" >>"$TEST_DIR/completions"
EOF
cat >"$workdir/bin/terraform" <<'EOF'
#!/bin/bash
exit 0
EOF
cat >"$workdir/bin/mise" <<'EOF'
#!/bin/bash
if [[ "$1" == completion ]]; then
  printf 'mise %s\n' "$*" >>"$TEST_DIR/completions"
fi
EOF
chmod +x "$workdir/bin/gh" "$workdir/bin/terraform" "$workdir/bin/mise"
printf '%s\n' 'printf "gcloud from HOME\n" >>"$TEST_DIR/completions"' >"$HOME/google-cloud-sdk/completion.zsh.inc"
printf '%s\n' 'printf "dart from HOME\n" >>"$TEST_DIR/completions"' >"$HOME/.dart-cli-completion/zsh-config.zsh"
(
  complete() {
    printf '%s\n' "$*" >>"$TEST_DIR/completions"
  }
  source config/.zsh/completions.zsh
)
diff -u <(printf '%s\n' 'gh completion -s zsh' 'gcloud from HOME' \
  "-o nospace -C $workdir/bin/terraform terraform" 'dart from HOME' 'mise completion zsh') "$workdir/completions"

printf '%s\n' 'install.sh と zsh 補完のテストに成功'
