extends RefCounted

# Each playthrough gets its own instance. Hands are Bailu's, not screen sides.
var scene := "archive"
var first_fold := ""
var opened: Array[String] = []
var pocket_seen := false
var hand := ""


func act(action: String) -> bool:
	match scene:
		"archive":
			if action in ["top", "middle", "bottom"] and not opened.has(action):
				if first_fold.is_empty():
					first_fold = action
				opened.append(action)
			elif action == "pocket" and not pocket_seen:
				pocket_seen = true
			elif action == "leave" and not first_fold.is_empty():
				scene = "greenhouse"
			else:
				return false
		"greenhouse":
			if action != "read_log":
				return false
			scene = "hands" if pocket_seen else "pocket"
		"pocket":
			if action != "pocket":
				return false
			pocket_seen = true
			scene = "hands"
		"hands":
			if action not in ["left", "right"]:
				return false
			hand = action
			scene = "receiver"
		"receiver":
			if action != "send":
				return false
			scene = "reply"
		"reply":
			if action != "compare":
				return false
			scene = "end"
		_:
			return false
	return true
