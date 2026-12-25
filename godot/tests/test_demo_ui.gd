extends SceneTree

const Demo = preload("res://demo/ui/opening_demo.tscn")

var failures: Array[String] = []


func _init() -> void:
    call_deferred("_run")


func _check(condition: bool, label: String) -> void:
    if condition:
        print("ok: " + label)
    else:
        failures.append(label)
        push_error("UI TEST FAILED: " + label)


func _frames(count: int) -> void:
    for i in count:
        await process_frame


func _open_ui() -> Node:
    var ui = Demo.instantiate()
    root.add_child(ui)
    await _frames(2)
    return ui


func _press(ui: Node, button_name: String) -> void:
    var button = ui.find_child(button_name, true, false)
    if button == null:
        _check(false, "button exists: " + button_name)
        return
    _check(button.is_visible_in_tree(), "button visible: " + button_name)
    _check(not button.disabled, "button enabled: " + button_name)
    button.pressed.emit()
    await _frames(1)


func _contains(ui: Node, label_name: String, expected: String) -> void:
    var label = ui.find_child(label_name, true, false)
    _check(label != null and label.text.contains(expected), "%s contains %s" % [label_name, expected])


func _intro(ui: Node) -> void:
    await _press(ui, "WakeButton")
    _check(ui.state.scene == "archive", "wake leaves archive")
    _contains(ui, "DialogueText", "你这次醒得比上次快")
    _check(ui.find_child("NoteButton", true, false).disabled, "scene gated during intro")
    await _press(ui, "DialogueContinueButton")
    _contains(ui, "DialogueText", "你会先看最后一句")
    await _press(ui, "DialogueContinueButton")
    _check(not ui.find_child("NoteButton", true, false).disabled, "scene released after intro")


func _run() -> void:
    print("--- route 1: signature first, late pocket, left ---")
    var ui = await _open_ui()
    _check(ui.find_child("WakeButton", true, false) == root.gui_get_focus_owner(), "wake button focused")
    await _intro(ui)
    _check(ui.find_child("NoteButton", true, false) == root.gui_get_focus_owner(), "note button focused after intro")

    await _press(ui, "DeviceButton")
    _check(ui.find_child("DevicePanel", true, false).visible, "device opens")
    _check(ui.find_child("NoteButton", true, false).disabled, "modal disables scene buttons")
    var lit := 0
    for i in 8:
        var slot = ui.find_child("DeviceSlot%d" % (i + 1), true, false)
        if slot != null and bool(slot.get_meta("lit")):
            lit += 1
    _check(lit == 3, "device has 8 slots and 3 lit")
    _contains(ui, "DeviceCount", "3 / 8")
    await _press(ui, "DeviceCloseButton")
    _check(not ui.find_child("NoteButton", true, false).disabled, "closing modal restores scene")

    await _press(ui, "ManualButton")
    _contains(ui, "ManualLine", "只有观察者能把记忆带到下一轮")
    await _press(ui, "ManualCloseButton")

    await _press(ui, "NoteButton")
    await _press(ui, "FoldBottomButton")
    _check(ui.state.first_fold == "bottom", "first fold is bottom")
    _contains(ui, "DialogueText", "果然")
    _check(not ui.find_child("NotePanel", true, false).is_visible_in_tree(), "first fold closes note")
    _check(not ui.state.pocket_seen, "pocket not seen early")

    await _press(ui, "DoorButton")
    _check(ui.state.scene == "greenhouse", "door reaches greenhouse")
    _check(ui.find_child("GreenhouseHotspots", true, false).visible, "greenhouse hotspots visible")
    await _press(ui, "SampleBookButton")
    _check(ui.state.scene == "pocket", "read_log exposes late pocket")
    _check(ui.find_child("SamplePanel", true, false).visible, "sample book opens")
    _contains(ui, "SampleSummary", "38")
    _contains(ui, "SampleRow37", "第 37 行")
    _contains(ui, "SampleRow37", "样本仍在早班工作服内")
    await _press(ui, "SampleCloseButton")
    _check(ui.state.scene == "pocket", "still need pocket")
    _check(ui.find_child("GreenhousePocketButton", true, false).visible, "late pocket button visible")
    await _press(ui, "GreenhousePocketButton")
    _check(ui.state.scene == "hands", "late pocket reaches hands")
    _check(ui.find_child("HandsPanel", true, false).visible, "hands panel opens")
    _check(ui.find_child("HandLeftButton", true, false).text.contains("左手"), "her left labeled")
    _check(ui.find_child("HandRightButton", true, false).text.contains("右手"), "her right labeled")
    await _press(ui, "HandLeftButton")
    _check(ui.state.hand == "left", "left hand stored")
    _check(ui.state.scene == "receiver", "hand choice reaches receiver")
    _check(ui.find_child("HandAnswerLabel", true, false).text == "上次答复　左手", "last answer shown")
    await _press(ui, "HandsContinueButton")
    await _press(ui, "SendButton")
    _check(ui.state.scene == "reply", "send reaches reply")
    _contains(ui, "ReplyLabel", "左手")
    await _press(ui, "CompareButton")
    _check(ui.state.scene == "end", "compare reaches end")
    _contains(ui, "CompareLeftLabel", "交班前")
    _contains(ui, "CompareRightLabel", "交班后")
    _contains(ui, "WallShoutSpeaker", "白露（隔墙）")
    _contains(ui, "WallShoutLabel", "再来一遍！这回你站我这边看。")
    _check(ui.find_child("TitleOverlay", true, false).visible == false, "compare waits before title")
    await _press(ui, "TitleContinueButton")
    _check(ui.state.scene == "end", "state remains end after confirm")
    _check(ui.find_child("TitleOverlay", true, false).visible, "title overlay visible")
    _contains(ui, "SubtitleLabel", "请再问我一次")
    await _press(ui, "ReplayButton")
    _check(ui.state.scene == "archive", "replay creates archive state")
    _check(ui.state.first_fold == "" and ui.state.opened.is_empty(), "replay clears notes")
    _check(ui.state.pocket_seen == false and ui.state.hand == "", "replay clears pocket and hand")
    _check(ui.find_child("WakeButton", true, false).visible, "replay returns to wake screen")
    _check(ui.find_child("FoldBottomButton", true, false).text.contains("折着"), "replay resets note text")

    print("--- route 2: middle first, early pocket, right ---")
    await _intro(ui)
    await _press(ui, "NoteButton")
    await _press(ui, "FoldMiddleButton")
    _check(ui.state.first_fold == "middle", "first fold is middle")
    _contains(ui, "DialogueText", "怎么了")
    await _press(ui, "PocketButton")
    _check(ui.state.pocket_seen, "early pocket stored")
    _contains(ui, "DialogueText", "纸袋")
    await _press(ui, "DoorButton")
    _check(ui.state.scene == "greenhouse", "route 2 reaches greenhouse")
    await _press(ui, "SampleBookButton")
    _check(ui.state.scene == "hands", "early pocket skips late pocket")
    await _press(ui, "SampleCloseButton")
    _check(ui.find_child("HandsPanel", true, false).visible, "hands open directly")
    await _press(ui, "HandRightButton")
    _check(ui.state.hand == "right", "right hand stored")
    _check(ui.find_child("HandChoiceLabel", true, false).text.contains("右手"), "right choice shown")
    _check(ui.find_child("HandAnswerLabel", true, false).text == "上次答复　左手", "last answer still shown")
    await _press(ui, "HandsContinueButton")
    await _press(ui, "SendButton")
    await _press(ui, "CompareButton")
    _check(ui.state.scene == "end", "route 2 reaches end")
    _contains(ui, "WallShoutLabel", "再来一遍！这回你站我这边看。")
    await _press(ui, "TitleContinueButton")
    _check(ui.find_child("TitleOverlay", true, false).visible, "route 2 reaches title")
    await _press(ui, "ReplayButton")

    print("--- extra: top-first reaction and re-reading keeps first_fold ---")
    await _intro(ui)
    await _press(ui, "NoteButton")
    await _press(ui, "FoldTopButton")
    _check(ui.state.first_fold == "top", "first fold is top")
    _contains(ui, "DialogueText", "今天倒是有点不一样")
    await _press(ui, "NoteButton")
    await _press(ui, "FoldBottomButton")
    _check(ui.state.first_fold == "top", "later fold does not replace first_fold")
    _check(ui.state.opened.size() == 2, "both folds opened")
    _check(ui.find_child("NotePanel", true, false).is_visible_in_tree(), "later fold keeps note open")
    await _press(ui, "FoldTopButton")
    _check(ui.state.first_fold == "top" and ui.state.opened.size() == 2, "re-reading stays stable")
    await _press(ui, "NoteCloseButton")

    ui.queue_free()
    await _frames(2)
    print("Opening UI scenarios checked: 3; failures: %s" % str(failures))
    quit(1 if failures.size() > 0 else 0)
