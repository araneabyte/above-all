extends RefCounted
# Presentation-only ring effects, bounded allocation; never uses combat RNG.
const LIMIT:=24
var items: Array[Dictionary]=[]

func reset() -> void:
	items.clear()

func emit(p: Vector2, color: Color, radius: float=30.0) -> void:
	if items.size()>=LIMIT:
		items.pop_front()
	items.append({"pos":p,"color":color,"radius":radius,"age":0})

func advance() -> void:
	for i in range(items.size()-1,-1,-1):
		items[i]["age"]=int(items[i]["age"])+1
		if int(items[i]["age"])>=24:
			items.remove_at(i)

func paint(canvas: Node2D) -> void:
	for item in items:
		var t:=float(item["age"])/24.0
		var c: Color=item["color"]
		c.a=(1.0-t)*0.65
		canvas.draw_arc(item["pos"],lerpf(8,float(item["radius"]),t),0,TAU,24,c,2,true)
