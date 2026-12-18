extends SceneTree
## godot --headless --path . --script tests/kitchen.gd
const SessionScript = preload("res://scripts/kitchen_session.gd")
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		push_error(what)

func run() -> void:
	var session = SessionScript.new()
	session.player = Vector2(0.3, -2.3)
	session.facing = Vector2(0, 1)
	session.use_primary()
	expect(not session.door_open and session.held == "", "too far away does nothing")
	session.player = session.stand["stove"]
	session.facing = Vector2(0, 1)
	session.use_primary()
	expect(session.notice.contains("灶台") and session.held == "", "the stove can be checked first")
	session.player = session.stand["fridge"]
	session.use_primary()
	expect(session.door_open and not session.inspecting, "E opens the door and does not force a view")
	session.use_close()
	expect(not session.door_open, "the door can close without taking food")
	session.use_primary()
	session.use_primary()
	expect(session.inspecting, "an open fridge can be looked into")
	session.click_food("milk")
	expect(session.held == "" and session.notice.contains("牛奶"), "milk stays in the fridge")
	session.click_food("egg")
	expect(session.held == "egg" and not session.inspecting, "the egg is in the hand and the view exits")
	expect(str(session.where["egg"]) == "fridge", "holding it does not move it onto the board")
	session.player = Vector2(0.3, -2.3)
	session.use_primary()
	expect(session.held == "egg", "the egg cannot be dropped from across the room")
	session.player = session.stand["prep"]
	session.facing = Vector2(0, 1)
	session.use_primary()
	expect(session.held == "" and str(session.where["egg"]) == "prep", "E at the board puts the egg down")
	session.use_primary()
	expect(session.held == "egg", "the egg can be picked up again")
	session.player = session.stand["fridge"]
	session.door_open = true
	session.use_primary()
	expect(session.held == "" and str(session.where["egg"]) == "fridge", "the egg can go back into the fridge")
	session.inspecting = true
	session.use_primary()
	expect(not session.inspecting and session.door_open, "leaving the fridge view keeps the door and the player")
	print("Kitchen checks finished with ", failed, " failures.")
	quit(1 if failed else 0)
