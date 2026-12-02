extends RefCounted

enum Phase { READY, RUNNING, PAUSED, DEFEATED, DEFEAT_PENDING }

var phase: Phase = Phase.READY
var seed_value: int = 1
var ticks: int = 0

func start(new_seed: int) -> void:
	seed_value = new_seed
	ticks = 0
	phase = Phase.RUNNING

func advance() -> void:
	if phase == Phase.RUNNING:
		ticks += 1

func toggle_pause() -> void:
	if phase == Phase.RUNNING:
		phase = Phase.PAUSED
	elif phase == Phase.PAUSED:
		phase = Phase.RUNNING

func suspend_defeat() -> bool:
	if phase!=Phase.RUNNING:
		return false
	phase=Phase.DEFEAT_PENDING
	return true

func resume_defeat() -> bool:
	if phase!=Phase.DEFEAT_PENDING:
		return false
	phase=Phase.RUNNING
	return true

func defeat() -> void:
	if phase in [Phase.RUNNING,Phase.DEFEAT_PENDING]:
		phase=Phase.DEFEATED

func reset() -> void:
	ticks = 0
	phase = Phase.READY
