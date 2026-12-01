extends RefCounted

const WINDOW: int = 12

static func relief(history: Array, assisted: bool) -> float:
	if not assisted:
		return 0.0
	var total:=0.0
	var weight:=0.0
	for i in range(maxi(0,history.size()-WINDOW),history.size()):
		var item: Dictionary=history[i]
		var age:=history.size()-i-1
		var recent:=1.0/(1.0+float(age)*0.24)
		var wave:=clampf(float(item.get("wave",0))/13.0,0,1)
		var time:=clampf(float(item.get("ticks",0))/3400.0,0,1)
		var bosses:=clampf(float(item.get("bosses",0))/3.0,0,1)
		var proficiency:=0.69*wave+0.20*time+0.11*bosses
		if bool(item.get("assist",false)):
			proficiency*=0.88
		total+=proficiency*recent
		weight+=recent
	if weight==0:
		return 0.25
	return clampf(0.45-0.39*total/weight,0.10,0.45)

static func summarize(history: Array,wave: int,score: int,ticks: int,assisted: bool=false,stats: Dictionary={}) -> Array:
	var result:=history.duplicate(true)
	result.append({"wave":maxi(0,wave),"score":maxi(0,score),"ticks":maxi(0,ticks),"assist":assisted,
		"bosses":maxi(0,int(stats.get("bosses",0))),"formations":maxi(0,int(stats.get("formations",0))),
		"cause":str(stats.get("cause",""))})
	while result.size()>WINDOW:
		result.pop_front()
	return result
