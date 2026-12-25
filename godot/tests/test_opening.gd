extends SceneTree

const Opening = preload("res://demo/opening_state.gd")
var failed := false


func check(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		push_error(label)


func _init() -> void:
	var count := 0
	for fold in ["top", "middle", "bottom"]:
		for early in [false, true]:
			for side in ["left", "right"]:
				var s = Opening.new()
				check(not s.act("leave") and not s.act("send"), "skip")
				check(s.act(fold) and not s.act(fold), "first fold")
				if early:
					check(s.act("pocket") and not s.act("pocket"), "early pocket")
					check(s.act("middle" if fold == "top" else "top"), "second fold")
				check(s.first_fold == fold and s.act("leave"), "remember")
				check(not s.act(side) and s.act("read_log"), "need log")
				if not early:
					check(s.scene == "pocket" and s.act("pocket"), "late pocket")
				check(s.scene == "hands" and s.act(side) and s.hand == side, "hand")
				check(not s.act("left") and not s.act("compare"), "lock hand")
				check(s.act("send") and s.act("compare") and s.scene == "end", "reply")
				check(not s.act("send"), "terminal")
				count += 1
	print("Opening routes checked: ", count, " failed: ", failed)
	quit(1 if failed else 0)
