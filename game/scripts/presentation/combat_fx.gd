extends RefCounted
# Presentation-only ring effects, bounded allocation; never uses combat RNG.
const LIMIT:=24
var items: Array[Dictionary]=[]

func reset() -> void:
	items.clear()

func emit(p: Vector2, color: Color, radius: float=30.0,kind: String="impact") -> void:
	if items.size()>=LIMIT:
		items.pop_front()
	items.append({"pos":p,"color":color,"radius":radius,"age":0,"kind":kind})

func advance() -> void:
	for i in range(items.size()-1,-1,-1):
		items[i]["age"]=int(items[i]["age"])+1
		if int(items[i]["age"])>=24:
			items.remove_at(i)

func paint(canvas: Node2D,bank: RefCounted) -> void:
	for item in items:
		var t:=float(item["age"])/24.0
		var c: Color=item["color"]
		c.a=(1.0-t)*0.65
		var radius:=lerpf(8,float(item["radius"]),t)
		if not bank.paint(canvas,"fx_"+str(item["kind"]),"burst",int(item["age"]),item["pos"],Vector2.ONE*radius*2,Color(1,1,1,1-t)):
			canvas.draw_arc(item["pos"],radius,0,TAU,24,c,2,true)
			canvas.draw_arc(item["pos"],radius*0.75,0,TAU,24,Color(c,c.a*0.45),1,true)
