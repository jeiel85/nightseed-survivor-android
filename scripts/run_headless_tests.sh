#!/usr/bin/env bash
# Headless checks shared by the PR workflow (tests.yml) and the release build
# (android-build.yml).
#
#   scripts/run_headless_tests.sh <godot-binary> [smoke|tests|sims|all]
#
#   smoke  boot the main menu and a battle scene
#   tests  godot/tests/verify_*.gd
#   sims   whole battles played to the end by bots
#   all    everything (default)
#
# The project must be imported first (two `--editor --quit-after` passes, see
# CLAUDE.md "Godot 빌드 quirks"). A check fails on a non-zero exit code, on a
# missing result marker, or on any runtime error line in its log.
set -uo pipefail

GODOT="${1:?usage: run_headless_tests.sh <godot-binary> [smoke|tests|sims|all]}"
MODE="${2:-all}"
LOG_DIR="${HEADLESS_LOG_DIR:-headless-logs}"
mkdir -p "$LOG_DIR"

FAIL='SCRIPT ERROR|USER ERROR|^ERROR: |Failed to load|Failed to instantiate|Invalid get index|Invalid call|Nonexistent function|Cannot call method|attempt to call|Parse Error|Compile Error'
IGNORE='ObjectDB instances leaked|Custom cursor shape|Blend file import|Game Services'
status=0

# run <name> <marker-or-empty> <godot args...>
run() {
  local name="$1" marker="$2"
  shift 2
  echo "::group::$name"
  "$GODOT" --headless --path godot "$@" 2>&1 | tee "$LOG_DIR/$name.log"
  local code=${PIPESTATUS[0]}
  echo "::endgroup::"
  if [ "$code" -ne 0 ]; then
    echo "::error::$name exited with code $code"
    status=1
  fi
  if [ -n "$marker" ] && ! grep -q "$marker" "$LOG_DIR/$name.log"; then
    echo "::error::$name did not print '$marker'"
    status=1
  fi
  local bad
  bad=$(grep -E "$FAIL" "$LOG_DIR/$name.log" | grep -vE "$IGNORE" || true)
  if [ -n "$bad" ]; then
    echo "::error::$name logged runtime errors:"
    echo "$bad"
    status=1
  fi
}

if [ "$MODE" = "smoke" ] || [ "$MODE" = "all" ]; then
  # Main menu (default scene): autoloads + main UI.
  run smoke-menu "" --quit-after 120
  # Battle scene: WaveManager, StoryBanner intro, HUD, signals.
  run smoke-game "" res://scenes/main/GameRoot.tscn --quit-after 600
fi

if [ "$MODE" = "tests" ] || [ "$MODE" = "all" ]; then
  run verify-save-resume "VERIFY_SAVE_RESUME: ALL OK" -s tests/verify_save_resume.gd
  run verify-ui-wiring "VERIFY_UI_WIRING: ALL OK" -s tests/verify_ui_wiring.gd
  run verify-shop "VERIFY_SHOP: ALL OK" -s tests/verify_shop.gd
  run verify-sprite-art "VERIFY_SPRITE_ART: ALL OK" -s tests/verify_sprite_art.gd
fi

if [ "$MODE" = "sims" ] || [ "$MODE" = "all" ]; then
  # A whole battle with no input, played to its end at 8x: level-ups, enemy
  # deaths, boss, result. Only the absence of runtime errors is judged here.
  run sim-afk "SIM_AFK_RESULT" -s tests/sim_afk_run.gd -- normal 8 afk
  # The same battle with a bot that plays: gems, evolutions, ultimate, chests,
  # drops. Three at once, because one battle says little about the balance.
  pids=()
  for i in 1 2 3; do
    (status=0; run "sim-play-$i" "SIM_AFK_RESULT" -s tests/sim_afk_run.gd -- normal 6 play >"$LOG_DIR/sim-play-$i.out"
     grep "::error" -A20 "$LOG_DIR/sim-play-$i.out"; exit $status) &
    pids+=($!)
  done
  for p in "${pids[@]}"; do wait "$p" || { echo "::error::a sim-play battle failed, see its log"; status=1; }; done
  grep -h SIM_AFK "$LOG_DIR"/sim-play-*.log
fi

if [ "$status" -ne 0 ]; then
  echo "Headless checks FAILED (logs in $LOG_DIR/)."
  exit 1
fi
echo "Headless checks passed."
