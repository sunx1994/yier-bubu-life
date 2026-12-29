extends "res://scripts/bear3d_lab/hybrid/checkpoint.gd"

func _init() -> void:
	filename = "bear_kitchen_3d_v1.bin"

# Validate on the detached copy, before the shared street or flat is swapped.
func _room(data: Dictionary) -> Room:
	var l := super._room(data)
	if not l: return null
	if l.flags.get("ingredient","fridge") not in ["fridge","hand","board","plate"]: return null
	if not l.flags.has("kitchen8"): return l
	var state = l.flags.kitchen8
	if not state is Dictionary: return null
	if state.get("lead") not in [0,1] or state.get("holder") not in [-1,0,1]: return null
	if not state.lead is int or not state.holder is int: return null
	if state.get("view") not in [0,1,2] or not state.view is int: return null
	if not state.get("door") is bool or not state.get("resume") is bool: return null
	if state.resume and l.place not in ["home","night"]: return null
	for key in ["p0","p1","lens"]:
		if not state.get(key) is Vector3 or not state[key].is_finite(): return null
	for key in ["r0","r1"]:
		if not state.get(key) is float or not is_finite(state[key]): return null
	var lens: Vector3 = state.lens
	if absf(lens.x)>PI+0.001 or lens.y<0.299 or lens.y>1.121 or lens.z<0.749 or lens.z>1.281: return null
	return l
