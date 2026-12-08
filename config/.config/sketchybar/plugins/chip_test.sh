#!/usr/bin/env bash
set -u

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

mkdir -p "$WORKDIR/bin"
cat >"$WORKDIR/bin/sketchybar" <<EOF
#!/usr/bin/env bash
if [ "\$1 \$2" = "--query displays" ]; then
  printf '[{"arrangement-id":2,"frame":{"x":1710,"y":0,"w":1080,"h":1920}},{"arrangement-id":1,"frame":{"x":0,"y":0,"w":1710,"h":1112}}]\n'
  exit 0
fi
printf '%s\n' "\$@" >>"$WORKDIR/sketchybar.log"
echo "---" >>"$WORKDIR/sketchybar.log"
EOF
cat >"$WORKDIR/bin/aerospace" <<'EOF'
#!/usr/bin/env bash
case "$1 $2" in
"list-workspaces --focused") printf '%s\n' "${FAKE_FOCUSED:-1}" ;;
"list-windows --all") printf '%b' "${FAKE_WINDOWS:-}" ;;
esac
EOF
chmod +x "$WORKDIR"/bin/*

PASS=0
FAIL=0

reset() {
  rm -rf "$WORKDIR/state" "$WORKDIR"/*.log
}

chip() {
  CHIP_STATE_DIR="$WORKDIR/state" CHIP_DURATION=${DURATION:-0.3} PATH="$WORKDIR/bin:$PATH" "$@" bash "$SCRIPT_DIR/chip.sh" ${ARG:-}
}

changed() {
  ARG= chip env SENDER=aerospace_workspace_change FOCUSED_WORKSPACE=1 FAKE_WINDOWS="${WINDOWS:-1|WezTerm\n}"
}

toggle() {
  ARG=toggle chip env
}

log() {
  cat "$WORKDIR/sketchybar.log" 2>/dev/null
}

count() {
  log | grep -c -- "^$1\$"
}

ok() {
  PASS=$((PASS + 1))
  printf '  \033[32mok\033[0m   %s\n' "$1"
}

ng() {
  FAIL=$((FAIL + 1))
  printf '  \033[31mFAIL\033[0m %s\n' "$1"
  [ $# -gt 1 ] && printf '       %s\n' "$2"
}

assert_contains() {
  local name=$1 haystack=$2 needle=$3
  case "$haystack" in
  *"$needle"*) ok "$name" ;;
  *) ng "$name" "expected to contain: $needle" ;;
  esac
}

assert_not_contains() {
  local name=$1 haystack=$2 needle=$3
  case "$haystack" in
  *"$needle"*) ng "$name" "expected not to contain: $needle" ;;
  *) ok "$name" ;;
  esac
}

assert_eq() {
  local name=$1 actual=$2 expected=$3
  if [ "$actual" = "$expected" ]; then ok "$name"; else ng "$name" "expected: $expected, got: $actual"; fi
}

echo "chip: ワークスペースの切り替え"
reset
changed
assert_contains "切り替えたら chip を出す" "$(log)" "y_offset=10"
assert_not_contains "出した直後は隠さない" "$(log)" "y_offset=-60"
assert_eq "出すときは 5 フレームですばやく動かす" "$(log | grep -A2 -- '^--animate$' | head -3 | tr '\n' ' ')" "--animate sin 5 "
sleep 0.6
assert_contains "しばらくたったら隠す" "$(log)" "y_offset=-60"

reset
ARG= chip env SENDER=aerospace_workspace_change FAKE_WINDOWS='1|WezTerm\n'
assert_eq "フォーカスが変わっただけなら出さない" "$(log)" ""

echo "chip: ウィンドウの移動"
reset
ARG=show chip env FAKE_WINDOWS='1|WezTerm\n'
assert_contains "移動したら chip を出す" "$(log)" "y_offset=10"
sleep 0.6
assert_contains "移動して出したときもしばらくたったら隠す" "$(log)" "y_offset=-60"

echo "chip: 続けて切り替える"
reset
DURATION=0.5 changed
sleep 0.3
DURATION=0.5 changed
sleep 0.3
assert_eq "最後の切り替えから数え直す" "$(count y_offset=-60)" "0"
sleep 0.5
assert_eq "最後の切り替えのあとに 1 回だけ隠す" "$(count y_offset=-60)" "1"

echo "chip: 出し入れの切り替え"
reset
toggle
assert_contains "切り替えで出す" "$(log)" "y_offset=10"
sleep 0.6
assert_not_contains "切り替えで出したときは自動で隠さない" "$(log)" "y_offset=-60"
changed
sleep 0.6
assert_not_contains "出したままワークスペースを切り替えても隠さない" "$(log)" "y_offset=-60"
toggle
assert_contains "もう一度切り替えると隠す" "$(log)" "y_offset=-60"

echo "chip: 位置"
reset
WINDOWS='1|WezTerm\n2|Obsidian\n3|Google Chrome\n3|Slack\n3|Finder\n' changed
assert_contains "メインの画面の中央に置く" "$(log)" "margin=759"

echo
echo "pass: $PASS, fail: $FAIL"
[ "$FAIL" -eq 0 ]
