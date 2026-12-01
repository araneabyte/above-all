extends RefCounted
# Local, bounded difficulty. This is not a server-verified ranking or ML service.
const WINDOW: int = 12

static func relief(history: Array, assisted: bool) -> float:
	if not assisted:
		return 0.0
	var total := 0.0
	var count := mini(history.size(),WINDOW)
	if count == 0:
		return 0.25
	for i in range(history.size()-count,history.size()):
		var item: Dictionary = history[i]
		total += clampf(float(item.get("wave",0))/12.0,0,1)
	return clampf(0.45-0.35*total/float(count),0.10,0.45)

static func summarize(history: Array, wave: int, score: int, ticks: int) -> Array:
	var result := history.duplicate(true)
	result.append({"wave":maxi(0,wave),"score":maxi(0,score),"ticks":maxi(0,ticks)})
	while result.size()>WINDOW:
		result.pop_front()
	return result
