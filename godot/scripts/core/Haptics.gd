class_name Haptics
extends RefCounted

## Handheld vibration behind the Settings toggle.
##
## Every buzz goes through here so `GameData.vibration_enabled` is honoured in
## one place. Android needs the VIBRATE permission (export_presets.cfg:
## permissions/vibrate) — without it the engine call is silently ignored.
## On desktop and web `Input.vibrate_handheld` does nothing.

const HIT_MS := 40        # player took damage
const LEVEL_UP_MS := 60   # level-up cards appear
const BOSS_MS := 220      # boss warning
const PREVIEW_MS := 40    # Settings: feedback when the toggle is switched on

static func buzz(duration_ms: int) -> void:
	if duration_ms <= 0 or not GameData.vibration_enabled:
		return
	Input.vibrate_handheld(duration_ms)
