extends RefCounted
# Accepted practice receipts acknowledge upload, not credits. Preserve local
# balances and conflicts; authoritative wallet is a separate snapshot.
static func apply(outbox: Dictionary, receipts: Array) -> Dictionary:
	var result:=outbox.duplicate(true)
	for receipt in receipts:
		if not receipt is Dictionary:
			continue
		var id:=str(receipt.get("id",""))
		if not result.has(id):
			continue
		var status:=str(receipt.get("status",""))
		if status=="practice_only":
			result[id]["status"]="practice_only"
		elif status in ["conflict","invalid","rejected"]:
			result[id]["status"]=status
	return result

static func batch(outbox: Dictionary) -> Array:
	var items: Array=[]
	for id in outbox:
		if str(outbox[id].get("status","pending"))=="pending":
			items.append(outbox[id].duplicate(true))
			if items.size()==50:
				break
	return items
