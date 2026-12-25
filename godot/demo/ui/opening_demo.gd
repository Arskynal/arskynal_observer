extends Control

const Opening = preload("res://demo/opening_state.gd")
const ARCHIVE_BG = preload("res://demo/art/archive_bg.png")
const GREENHOUSE_BG = preload("res://demo/art/greenhouse_bg.png")
const LAN_SIDE = preload("res://demo/art/lan_side.png")
const LAN_FRONT = preload("res://demo/art/lan_front.png")
const BAILU_SIDE = preload("res://demo/art/bailu_side.png")
const BAILU_FRONT = preload("res://demo/art/bailu_front.png")
const HAND_OPEN_RIGHT = preload("res://demo/art/hand_open_right.png")
const HAND_OPEN_LEFT = preload("res://demo/art/hand_open_left.png")
const HAND_FIST_RIGHT = preload("res://demo/art/hand_fist_right.png")
const HAND_FIST_LEFT = preload("res://demo/art/hand_fist_left.png")

const INK := Color("#2b2218")
const PAPER := Color("#f3e7ce")
const PAPER_DARK := Color("#ead9b8")
const CREAM := Color("#f2e8d2")
const MUTED := Color("#b8aa90")
const ACCENT := Color("#e0b86a")
const DARK := Color(0.055, 0.085, 0.115, 0.96)
const DARK_EDGE := Color("#a88a56")

const FOLD_PREFIX := {"top": "上格", "middle": "中格", "bottom": "下格"}
const FOLD_TEXT := {
    "top": "先去温室。",
    "middle": "别让岚看见叶子。",
    "bottom": "——上一次醒来的你"
}

var state = Opening.new()
var _intro_active := false
var _modal_active := false
var _dialogue_lines: Array = []
var _dialogue_index := 0
var _dialogue_done: Callable = Callable()

var scene_layer: Control
var background: TextureRect
var lan: TextureRect
var bailu: TextureRect
var archive_hotspots: Control
var greenhouse_hotspots: Control
var note_button: Button
var manual_button: Button
var device_button: Button
var pocket_button: Button
var door_button: Button
var sample_button: Button
var puddle_button: Button
var greenhouse_pocket_button: Button

var dialogue: Panel
var dialogue_name: Label
var dialogue_text: Label
var dialogue_continue: Button
var modal: Control
var modal_dim: ColorRect
var _modals: Array[Panel] = []
var _scene_buttons: Array[Button] = []

var note_panel: Panel
var note_close_button: Button
var fold_buttons := {}
var manual_panel: Panel
var manual_close_button: Button
var device_panel: Panel
var device_close_button: Button
var device_slots: Array[ColorRect] = []
var sample_panel: Panel
var sample_close_button: Button
var hands_panel: Panel
var hands_question: Label
var hands_hint: Label
var hand_right_open_tex: TextureRect
var hand_left_open_tex: TextureRect
var hand_right_open_button: Button
var hand_left_open_button: Button
var hand_result_right_tex: TextureRect
var hand_result_left_tex: TextureRect
var hand_result_right_label: Label
var hand_result_left_label: Label
var hand_result_title: Label
var hand_choice_label: Label
var hand_answer_label: Label
var hands_continue_button: Button
var receiver_panel: Panel
var send_button: Button
var reply_panel: Panel
var reply_label: Label
var compare_button: Button
var compare_panel: Panel
var compare_left_label: Label
var compare_right_label: Label
var title_continue_button: Button
var start_overlay: Button
var title_overlay: Panel
var replay_button: Button


func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _apply_theme()
    _build_scene()
    _build_dialogue()
    _build_modal()
    _build_start_and_title()
    _refresh_note_buttons()
    _refresh_greenhouse_buttons()
    _show_start()


func _unhandled_input(event: InputEvent) -> void:
    if start_overlay.visible and event is InputEventKey and event.pressed and not event.echo:
        _start_demo()
        accept_event()


func _apply_theme() -> void:
    var font := SystemFont.new()
    font.font_names = PackedStringArray(["Microsoft YaHei", "SimHei", "Noto Sans CJK SC", "PingFang SC"])
    var t := Theme.new()
    t.default_font = font
    t.default_font_size = 20
    theme = t


func _box(bg: Color, border: Color, width: int = 1, radius: int = 6, pad: int = 0) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = border
    s.border_width_left = width
    s.border_width_right = width
    s.border_width_top = width
    s.border_width_bottom = width
    s.corner_radius_top_left = radius
    s.corner_radius_top_right = radius
    s.corner_radius_bottom_left = radius
    s.corner_radius_bottom_right = radius
    s.content_margin_left = pad
    s.content_margin_right = pad
    s.content_margin_top = pad
    s.content_margin_bottom = pad
    return s


func _place(control: Control, rect: Rect2) -> void:
    control.position = rect.position
    control.size = rect.size


func _label(sname: String, text: String, font_size: int, color: Color, rect: Rect2, parent: Control, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
    var l := Label.new()
    if not sname.is_empty():
        l.name = sname
    l.text = text
    l.position = rect.position
    l.size = rect.size
    l.add_theme_font_size_override("font_size", font_size)
    l.add_theme_color_override("font_color", color)
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    l.horizontal_alignment = align
    parent.add_child(l)
    return l


func _button(sname: String, text: String, rect: Rect2, parent: Control, paper: bool = false, font_size: int = 18) -> Button:
    var b := Button.new()
    b.name = sname
    b.text = text
    b.position = rect.position
    b.size = rect.size
    b.focus_mode = Control.FOCUS_ALL
    b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    var bg := PAPER_DARK if paper else Color(0.05, 0.07, 0.09, 0.72)
    var edge := Color("#9b8358") if paper else DARK_EDGE
    b.add_theme_stylebox_override("normal", _box(bg, edge, 1, 5, 12))
    b.add_theme_stylebox_override("hover", _box(bg.lightened(0.12) if paper else Color(0.10, 0.14, 0.18, 0.86), ACCENT, 1, 5, 12))
    b.add_theme_stylebox_override("pressed", _box(bg.darkened(0.12), ACCENT, 1, 5, 12))
    b.add_theme_stylebox_override("focus", _box(Color(0, 0, 0, 0), ACCENT, 2, 5, 12))
    b.add_theme_stylebox_override("disabled", _box(Color(0.05, 0.07, 0.09, 0.35), Color(0.5, 0.5, 0.5, 0.4), 1, 5, 12))
    var fg := INK if paper else CREAM
    b.add_theme_color_override("font_color", fg)
    b.add_theme_color_override("font_hover_color", fg)
    b.add_theme_color_override("font_pressed_color", fg)
    b.add_theme_color_override("font_focus_color", fg)
    b.add_theme_color_override("font_disabled_color", Color(0.55, 0.52, 0.47, 0.7))
    b.add_theme_font_size_override("font_size", font_size)
    parent.add_child(b)
    return b


func _texture(tex: Texture2D, rect: Rect2, parent: Control) -> TextureRect:
    var t := TextureRect.new()
    t.texture = tex
    t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    t.mouse_filter = Control.MOUSE_FILTER_IGNORE
    t.position = rect.position
    t.size = rect.size
    parent.add_child(t)
    return t


func _panel(sname: String, rect: Rect2, parent: Control, paper: bool = true) -> Panel:
    var p := Panel.new()
    p.name = sname
    p.position = rect.position
    p.size = rect.size
    p.add_theme_stylebox_override("panel", _box(PAPER if paper else DARK, DARK_EDGE, 2, 8, 18))
    p.visible = false
    parent.add_child(p)
    return p


func _build_scene() -> void:
    scene_layer = Control.new()
    scene_layer.name = "SceneLayer"
    scene_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(scene_layer)
    scene_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    background = TextureRect.new()
    background.name = "Background"
    background.texture = ARCHIVE_BG
    background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    scene_layer.add_child(background)
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    lan = _texture(LAN_SIDE, Rect2(635, 150, 230, 332), scene_layer)
    lan.name = "Lan"
    bailu = _texture(BAILU_SIDE, Rect2(845, 95, 270, 580), scene_layer)
    bailu.name = "Bailu"
    bailu.visible = false

    archive_hotspots = Control.new()
    archive_hotspots.name = "ArchiveHotspots"
    archive_hotspots.mouse_filter = Control.MOUSE_FILTER_IGNORE
    scene_layer.add_child(archive_hotspots)
    _place(archive_hotspots, Rect2(0, 0, 1280, 720))

    note_button = _button("NoteButton", "查看纸条", Rect2(430, 405, 200, 46), archive_hotspots)
    note_button.pressed.connect(_on_note_button)
    manual_button = _button("ManualButton", "查看手册", Rect2(250, 410, 160, 46), archive_hotspots)
    manual_button.pressed.connect(_on_manual_button)
    device_button = _button("DeviceButton", "查看装置", Rect2(950, 285, 180, 46), archive_hotspots)
    device_button.pressed.connect(_on_device_button)
    pocket_button = _button("PocketButton", "摸口袋", Rect2(170, 480, 150, 44), archive_hotspots)
    pocket_button.pressed.connect(_on_pocket_archive)
    door_button = _button("DoorButton", "温室 →", Rect2(1090, 240, 160, 56), archive_hotspots, false, 20)
    door_button.pressed.connect(_on_door)
    _scene_buttons.append_array([note_button, manual_button, device_button, pocket_button, door_button])

    greenhouse_hotspots = Control.new()
    greenhouse_hotspots.name = "GreenhouseHotspots"
    greenhouse_hotspots.mouse_filter = Control.MOUSE_FILTER_IGNORE
    scene_layer.add_child(greenhouse_hotspots)
    _place(greenhouse_hotspots, Rect2(0, 0, 1280, 720))
    greenhouse_hotspots.visible = false

    sample_button = _button("SampleBookButton", "翻采样册", Rect2(360, 470, 190, 44), greenhouse_hotspots)
    sample_button.pressed.connect(_on_sample_book)
    puddle_button = _button("PuddleButton", "看积水", Rect2(590, 470, 160, 44), greenhouse_hotspots)
    puddle_button.pressed.connect(_on_puddle)
    greenhouse_pocket_button = _button("GreenhousePocketButton", "摸口袋", Rect2(360, 470, 190, 44), greenhouse_hotspots)
    greenhouse_pocket_button.pressed.connect(_on_greenhouse_pocket)
    greenhouse_pocket_button.visible = false
    _scene_buttons.append_array([sample_button, puddle_button, greenhouse_pocket_button])


func _build_dialogue() -> void:
    dialogue = Panel.new()
    dialogue.name = "Dialogue"
    dialogue.position = Vector2(70, 540)
    dialogue.size = Vector2(1140, 160)
    dialogue.mouse_filter = Control.MOUSE_FILTER_STOP
    dialogue.add_theme_stylebox_override("panel", _box(Color(0.035, 0.055, 0.075, 0.94), DARK_EDGE, 2, 6, 18))
    add_child(dialogue)
    dialogue.visible = false

    dialogue_name = _label("DialogueName", "", 22, ACCENT, Rect2(34, 16, 300, 32), dialogue)
    var rule := ColorRect.new()
    rule.name = "DialogueRule"
    rule.color = Color(0.66, 0.56, 0.38, 0.55)
    rule.position = Vector2(34, 52)
    rule.size = Vector2(1030, 1)
    rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dialogue.add_child(rule)
    dialogue_text = _label("DialogueText", "", 26, CREAM, Rect2(34, 62, 950, 80), dialogue)
    dialogue_continue = _button("DialogueContinueButton", "继续", Rect2(1020, 100, 90, 38), dialogue, false, 18)
    dialogue_continue.pressed.connect(_on_dialogue_continue)


func _build_modal() -> void:
    modal = Control.new()
    modal.name = "Modal"
    modal.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(modal)
    modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    modal.visible = false

    modal_dim = ColorRect.new()
    modal_dim.name = "ModalDim"
    modal_dim.color = Color(0, 0, 0, 0.62)
    modal_dim.mouse_filter = Control.MOUSE_FILTER_STOP
    modal.add_child(modal_dim)
    modal_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    _build_note_panel()
    _build_manual_panel()
    _build_device_panel()
    _build_sample_panel()
    _build_hands_panel()
    _build_receiver_panel()
    _build_reply_panel()
    _build_compare_panel()


func _build_note_panel() -> void:
    note_panel = _panel("NotePanel", Rect2(270, 60, 740, 540), modal, true)
    _modals.append(note_panel)
    _label("NoteTitle", "上一班留下的纸条", 26, INK, Rect2(40, 20, 660, 40), note_panel)
    _label("NoteHint", "三格都可以先展开。", 18, Color("#6b5a3e"), Rect2(40, 60, 660, 28), note_panel)
    var folds := ["top", "middle", "bottom"]
    var ys := [100, 210, 320]
    for i in 3:
        var fold: String = folds[i]
        var b := _button("Fold%sButton" % fold.capitalize(), "", Rect2(70, ys[i], 600, 96), note_panel, true, 22)
        b.alignment = HORIZONTAL_ALIGNMENT_LEFT
        b.pressed.connect(_on_fold.bind(fold))
        fold_buttons[fold] = b
    note_close_button = _button("NoteCloseButton", "收好纸条", Rect2(300, 446, 140, 46), note_panel, true, 20)
    note_close_button.pressed.connect(_on_note_close)


func _build_manual_panel() -> void:
    manual_panel = _panel("ManualPanel", Rect2(300, 120, 680, 420), modal, true)
    _modals.append(manual_panel)
    _label("ManualTitle", "观测者手册 · 第 38 版", 26, INK, Rect2(40, 24, 600, 40), manual_panel)
    _label("ManualLine", "只有观察者能把记忆带到下一轮。", 24, INK, Rect2(40, 100, 600, 80), manual_panel)
    _label("ManualNote", "（页边有刚改过的墨迹。）", 18, Color("#6b5a3e"), Rect2(40, 200, 600, 40), manual_panel)
    manual_close_button = _button("ManualCloseButton", "合上手册", Rect2(270, 330, 140, 46), manual_panel, true, 20)
    manual_close_button.pressed.connect(_on_manual_close)


func _build_device_panel() -> void:
    device_panel = _panel("DevicePanel", Rect2(350, 120, 580, 420), modal, false)
    _modals.append(device_panel)
    _label("DeviceTitle", "记忆装置", 26, CREAM, Rect2(40, 22, 500, 40), device_panel)
    _label("DeviceCount", "已归档 3 / 8", 22, ACCENT, Rect2(40, 74, 500, 36), device_panel)
    for i in 8:
        var slot := ColorRect.new()
        slot.name = "DeviceSlot%d" % (i + 1)
        slot.position = Vector2(100 + (i % 4) * 90, 140 + int(i / 4) * 86)
        slot.size = Vector2(64, 64)
        slot.color = Color("#d6a85a") if i < 3 else Color(0.12, 0.16, 0.2, 1.0)
        slot.set_meta("lit", i < 3)
        device_panel.add_child(slot)
        device_slots.append(slot)
    device_close_button = _button("DeviceCloseButton", "关闭装置", Rect2(220, 340, 140, 46), device_panel, false, 20)
    device_close_button.pressed.connect(_on_device_close)


func _build_sample_panel() -> void:
    sample_panel = _panel("SamplePanel", Rect2(270, 60, 740, 540), modal, true)
    _modals.append(sample_panel)
    _label("SampleTitle", "采样册", 26, INK, Rect2(40, 20, 600, 40), sample_panel)
    _label("SampleSummary", "同一个日期，登记了 38 次。", 22, INK, Rect2(40, 70, 660, 36), sample_panel)
    var highlight := ColorRect.new()
    highlight.name = "SampleHighlight"
    highlight.color = Color("#dbe6c4")
    highlight.position = Vector2(60, 236)
    highlight.size = Vector2(620, 40)
    highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
    sample_panel.add_child(highlight)
    _label("SampleRow35", "第 35 行　　第 1 天　　采样记录", 19, INK, Rect2(70, 155, 620, 32), sample_panel)
    _label("SampleRow36", "第 36 行　　第 1 天　　采样记录", 19, INK, Rect2(70, 195, 620, 32), sample_panel)
    _label("SampleRow37", "第 37 行　　第 1 天　　借样申请 · 样本仍在早班工作服内", 19, INK, Rect2(70, 238, 620, 36), sample_panel)
    _label("SampleRow38", "第 38 行　　第 1 天　　采样记录", 19, INK, Rect2(70, 280, 620, 32), sample_panel)
    sample_close_button = _button("SampleCloseButton", "合上采样册", Rect2(300, 446, 140, 46), sample_panel, true, 20)
    sample_close_button.pressed.connect(_on_sample_close)


func _build_hands_panel() -> void:
    hands_panel = _panel("HandsPanel", Rect2(250, 70, 780, 540), modal, false)
    _modals.append(hands_panel)
    hands_question = _label("HandsQuestion", "白露：你是来拿叶子的，还是来还叶子的？", 22, CREAM, Rect2(40, 22, 700, 40), hands_panel)
    hands_hint = _label("HandsHint", "白露摊开双手。把纸袋放进哪一只？", 18, MUTED, Rect2(40, 66, 700, 30), hands_panel)

    hand_right_open_tex = _texture(HAND_OPEN_RIGHT, Rect2(100, 110, 180, 208), hands_panel)
    hand_left_open_tex = _texture(HAND_OPEN_LEFT, Rect2(500, 110, 180, 208), hands_panel)
    hand_right_open_button = _button("HandRightButton", "白露的右手（画面左侧）", Rect2(70, 330, 240, 50), hands_panel, false, 18)
    hand_left_open_button = _button("HandLeftButton", "白露的左手（画面右侧）", Rect2(470, 330, 240, 50), hands_panel, false, 18)
    hand_right_open_button.pressed.connect(_on_hand.bind("right"))
    hand_left_open_button.pressed.connect(_on_hand.bind("left"))

    hand_result_right_tex = _texture(HAND_FIST_RIGHT, Rect2(100, 110, 180, 208), hands_panel)
    hand_result_left_tex = _texture(HAND_FIST_LEFT, Rect2(500, 110, 180, 208), hands_panel)
    hand_result_right_label = _label("HandResultRight", "白露的右手", 18, CREAM, Rect2(70, 330, 240, 30), hands_panel)
    hand_result_left_label = _label("HandResultLeft", "白露的左手", 18, CREAM, Rect2(470, 330, 240, 30), hands_panel)
    hand_result_title = _label("HandResultTitle", "白露合起双手。", 22, CREAM, Rect2(40, 370, 700, 30), hands_panel)
    hand_choice_label = _label("HandChoiceLabel", "", 20, CREAM, Rect2(40, 405, 700, 30), hands_panel)
    hand_answer_label = _label("HandAnswerLabel", "上次答复　左手", 30, ACCENT, Rect2(40, 442, 700, 42), hands_panel, HORIZONTAL_ALIGNMENT_CENTER)
    hands_continue_button = _button("HandsContinueButton", "去接收器", Rect2(300, 490, 180, 46), hands_panel, false, 20)
    hands_continue_button.pressed.connect(_on_hands_continue)
    _set_open_hand_visual(false)


func _build_receiver_panel() -> void:
    receiver_panel = _panel("ReceiverPanel", Rect2(340, 150, 600, 360), modal, false)
    _modals.append(receiver_panel)
    _label("ReceiverTitle", "观测台接收器", 26, CREAM, Rect2(40, 30, 520, 40), receiver_panel)
    _label("ReceiverHint", "本班询问：叶子在哪只手？", 22, MUTED, Rect2(40, 105, 520, 36), receiver_panel)
    send_button = _button("SendButton", "发送本班询问", Rect2(190, 240, 220, 52), receiver_panel, false, 22)
    send_button.pressed.connect(_on_send)


func _build_reply_panel() -> void:
    reply_panel = _panel("ReplyPanel", Rect2(340, 150, 600, 360), modal, false)
    _modals.append(reply_panel)
    _label("ReplyTitle", "接收器", 26, CREAM, Rect2(40, 30, 520, 40), reply_panel)
    reply_label = _label("ReplyLabel", "收到：左手", 40, ACCENT, Rect2(40, 120, 520, 60), reply_panel, HORIZONTAL_ALIGNMENT_CENTER)
    _label("ReplySignal", "信号中断。", 20, MUTED, Rect2(40, 190, 520, 30), reply_panel, HORIZONTAL_ALIGNMENT_CENTER)
    compare_button = _button("CompareButton", "对照单据", Rect2(200, 260, 200, 50), reply_panel, false, 22)
    compare_button.pressed.connect(_on_compare)


func _build_compare_panel() -> void:
    compare_panel = _panel("ComparePanel", Rect2(240, 110, 800, 500), modal, false)
    _modals.append(compare_panel)
    _label("CompareTitle", "对照单据", 26, CREAM, Rect2(40, 24, 720, 40), compare_panel)
    var left_card := Panel.new()
    left_card.name = "CompareLeftCard"
    left_card.position = Vector2(60, 100)
    left_card.size = Vector2(310, 250)
    left_card.add_theme_stylebox_override("panel", _box(PAPER, DARK_EDGE, 2, 6, 0))
    compare_panel.add_child(left_card)
    var right_card := Panel.new()
    right_card.name = "CompareRightCard"
    right_card.position = Vector2(430, 100)
    right_card.size = Vector2(310, 250)
    right_card.add_theme_stylebox_override("panel", _box(PAPER, DARK_EDGE, 2, 6, 0))
    compare_panel.add_child(right_card)
    compare_left_label = _label("CompareLeftLabel", "答复生成\n交班前", 30, INK, Rect2(80, 130, 270, 90), compare_panel, HORIZONTAL_ALIGNMENT_CENTER)
    _label("CompareLeftNote", "内容：左手", 20, INK, Rect2(80, 240, 270, 30), compare_panel, HORIZONTAL_ALIGNMENT_CENTER)
    compare_right_label = _label("CompareRightLabel", "本次发问\n交班后", 30, INK, Rect2(450, 130, 270, 90), compare_panel, HORIZONTAL_ALIGNMENT_CENTER)
    _label("CompareRightNote", "问题：叶子在哪只手？", 20, INK, Rect2(450, 240, 270, 30), compare_panel, HORIZONTAL_ALIGNMENT_CENTER)
    var shout_box := Panel.new()
    shout_box.name = "WallShoutBox"
    shout_box.position = Vector2(40, 358)
    shout_box.size = Vector2(720, 56)
    shout_box.add_theme_stylebox_override("panel", _box(Color(0.03, 0.045, 0.06, 0.86), Color(0.36, 0.43, 0.38), 1, 4, 8))
    compare_panel.add_child(shout_box)
    _label("WallShoutSpeaker", "白露（隔墙）", 18, ACCENT, Rect2(56, 370, 150, 30), compare_panel)
    _label("WallShoutLabel", "再来一遍！这回你站我这边看。", 22, CREAM, Rect2(210, 368, 540, 36), compare_panel)
    title_continue_button = _button("TitleContinueButton", "继续", Rect2(310, 430, 180, 50), compare_panel, false, 22)
    title_continue_button.pressed.connect(_on_compare_continue)


func _build_start_and_title() -> void:
    start_overlay = Button.new()
    start_overlay.name = "WakeButton"
    start_overlay.text = "点击 / 按 Enter 醒来"
    start_overlay.focus_mode = Control.FOCUS_ALL
    start_overlay.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    start_overlay.add_theme_font_size_override("font_size", 30)
    start_overlay.add_theme_color_override("font_color", CREAM)
    start_overlay.add_theme_color_override("font_hover_color", CREAM)
    start_overlay.add_theme_color_override("font_focus_color", CREAM)
    start_overlay.add_theme_stylebox_override("normal", _box(Color("#05080b"), Color("#a88a56"), 0, 0, 0))
    start_overlay.add_theme_stylebox_override("hover", _box(Color("#080d12"), Color("#a88a56"), 0, 0, 0))
    start_overlay.add_theme_stylebox_override("pressed", _box(Color("#020405"), Color("#a88a56"), 0, 0, 0))
    start_overlay.add_theme_stylebox_override("focus", _box(Color("#05080b"), ACCENT, 2, 0, 0))
    add_child(start_overlay)
    start_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    start_overlay.pressed.connect(_start_demo)

    title_overlay = _panel("TitleOverlay", Rect2(0, 0, 1280, 720), self, false)
    title_overlay.add_theme_stylebox_override("panel", _box(Color("#05080b"), Color("#a88a56"), 0, 0, 0))
    _label("TitleLabel", "第零代观察者", 58, CREAM, Rect2(0, 220, 1280, 90), title_overlay, HORIZONTAL_ALIGNMENT_CENTER)
    _label("SubtitleLabel", "请再问我一次", 34, ACCENT, Rect2(0, 320, 1280, 60), title_overlay, HORIZONTAL_ALIGNMENT_CENTER)
    _label("TitleEnd", "试玩结束", 18, MUTED, Rect2(0, 410, 1280, 30), title_overlay, HORIZONTAL_ALIGNMENT_CENTER)
    replay_button = _button("ReplayButton", "重玩", Rect2(560, 500, 160, 50), title_overlay, false, 22)
    replay_button.pressed.connect(_on_replay)


func _refresh_note_buttons() -> void:
    for fold in ["top", "middle", "bottom"]:
        var b: Button = fold_buttons[fold]
        if state.opened.has(fold):
            b.text = "%s　%s" % [FOLD_PREFIX[fold], FOLD_TEXT[fold]]
        else:
            b.text = "%s　（折着，点击展开）" % FOLD_PREFIX[fold]


func _refresh_greenhouse_buttons() -> void:
    sample_button.visible = state.scene == "greenhouse"
    greenhouse_pocket_button.visible = state.scene in ["pocket", "hands"]
    greenhouse_pocket_button.text = "摸口袋" if state.scene == "pocket" else "拿出纸袋"


func _refresh_scene_enabled() -> void:
    var enabled := not _modal_active and not _intro_active and not start_overlay.visible and not title_overlay.visible
    for b in _scene_buttons:
        b.disabled = not enabled


func _set_pose(sprite: TextureRect, tex: Texture2D) -> void:
    if sprite.texture == tex:
        return
    sprite.texture = tex
    sprite.modulate = Color(1, 1, 1, 0.35)
    var tween := create_tween()
    tween.tween_property(sprite, "modulate", Color.WHITE, 0.18)


func _show_dialogue(speaker: String, lines: Array, done = null) -> void:
    if lines.is_empty():
        return
    _dialogue_lines = lines
    _dialogue_index = 0
    _dialogue_done = done if done != null else Callable()
    dialogue_name.text = speaker
    dialogue_text.text = _dialogue_lines[0]
    dialogue.visible = true
    dialogue_continue.grab_focus()


func _on_dialogue_continue() -> void:
    _dialogue_index += 1
    if _dialogue_index >= _dialogue_lines.size():
        dialogue.visible = false
        var done := _dialogue_done
        _dialogue_done = Callable()
        if done.is_valid():
            done.call()
        _focus_scene()
        return
    dialogue_text.text = _dialogue_lines[_dialogue_index]


func _focus_scene() -> void:
    if _modal_active or start_overlay.visible or title_overlay.visible:
        return
    match state.scene:
        "archive":
            note_button.grab_focus()
        "greenhouse":
            sample_button.grab_focus()
        "pocket":
            greenhouse_pocket_button.grab_focus()


func _open_modal(panel: Panel, focus: Control = null) -> void:
    _modal_active = true
    dialogue.visible = false
    _refresh_scene_enabled()
    modal.visible = true
    for p in _modals:
        p.visible = p == panel
    if focus != null:
        focus.grab_focus()


func _close_modal(focus: Control = null) -> void:
    _modal_active = false
    modal.visible = false
    _refresh_scene_enabled()
    if focus != null:
        focus.grab_focus()


func _hide_modals() -> void:
    _modal_active = false
    modal.visible = false
    for p in _modals:
        p.visible = false


func _first_unopened_fold() -> Control:
    for fold in ["top", "middle", "bottom"]:
        if not state.opened.has(fold):
            return fold_buttons[fold]
    return note_close_button


func _on_note_button() -> void:
    _refresh_note_buttons()
    _open_modal(note_panel, _first_unopened_fold())


func _on_note_close() -> void:
    _close_modal(note_button)


func _on_fold(fold: String) -> void:
    var was_first: bool = state.opened.is_empty()
    if not state.act(fold):
        return
    _refresh_note_buttons()
    if was_first:
        _close_modal()
        _first_fold_reaction(fold)


func _first_fold_reaction(fold: String) -> void:
    if fold == "top":
        _set_pose(lan, LAN_FRONT)
        _show_dialogue("岚", ["（他停下笔，第一次抬起眼。）今天倒是有点不一样。"])
    elif fold == "middle":
        _show_dialogue("岚", ["（他注意到你的视线。）怎么了？"])
    else:
        _set_pose(lan, LAN_FRONT)
        _show_dialogue("岚", ["（他把茶推过来。杯沿轻碰桌面。）……果然。连这个习惯都没变。"])


func _on_manual_button() -> void:
    _open_modal(manual_panel, manual_close_button)


func _on_manual_close() -> void:
    _close_modal(manual_button)


func _on_device_button() -> void:
    _open_modal(device_panel, device_close_button)


func _on_device_close() -> void:
    _close_modal(device_button)


func _on_pocket_archive() -> void:
    if state.pocket_seen:
        _show_dialogue("旁白", ["纸袋还在口袋里。"])
    elif state.act("pocket"):
        _show_dialogue("旁白", ["你摸到一只密封的纸袋。隔着纸，能摸到叶子的轮廓。"])


func _on_door() -> void:
    if state.act("leave"):
        _enter_greenhouse()
    else:
        _show_dialogue("旁白", ["纸条还没打开。至少先看一格。"])


func _enter_greenhouse() -> void:
    background.texture = GREENHOUSE_BG
    lan.visible = false
    bailu.visible = true
    _set_pose(bailu, BAILU_SIDE)
    archive_hotspots.visible = false
    greenhouse_hotspots.visible = true
    _refresh_greenhouse_buttons()
    _show_dialogue("白露", ["鞋别踩那滩水。"])


func _on_puddle() -> void:
    _show_dialogue("白露", ["……鞋。"])


func _on_sample_book() -> void:
    if state.act("read_log"):
        _refresh_greenhouse_buttons()
        _open_modal(sample_panel, sample_close_button)


func _on_sample_close() -> void:
    _close_modal()
    _set_pose(bailu, BAILU_FRONT)
    _refresh_greenhouse_buttons()
    if state.scene == "pocket":
        _show_dialogue("白露", ["你是来拿叶子的，还是来还叶子的？"])
    elif state.scene == "hands":
        _show_hands_modal()


func _on_greenhouse_pocket() -> void:
    if state.scene == "pocket":
        if state.act("pocket"):
            _refresh_greenhouse_buttons()
            _show_hands_modal()
    elif state.scene == "hands":
        _show_hands_modal()


func _set_open_hand_visual(visible_open: bool) -> void:
    hand_right_open_tex.visible = visible_open
    hand_left_open_tex.visible = visible_open
    hand_right_open_button.visible = visible_open
    hand_left_open_button.visible = visible_open
    hand_result_right_tex.visible = not visible_open
    hand_result_left_tex.visible = not visible_open
    hand_result_right_label.visible = not visible_open
    hand_result_left_label.visible = not visible_open
    hand_result_title.visible = not visible_open
    hand_choice_label.visible = not visible_open
    hand_answer_label.visible = not visible_open
    hands_continue_button.visible = not visible_open
    hands_hint.visible = visible_open


func _show_hands_modal() -> void:
    _set_pose(bailu, BAILU_FRONT)
    _set_open_hand_visual(true)
    _open_modal(hands_panel, hand_right_open_button)


func _on_hand(side: String) -> void:
    if not state.act(side):
        return
    _set_open_hand_visual(false)
    hand_choice_label.text = "你放进了白露的%s。" % ("左手" if side == "left" else "右手")
    hand_answer_label.text = "上次答复　左手"
    hands_continue_button.grab_focus()


func _on_hands_continue() -> void:
    _open_modal(receiver_panel, send_button)


func _on_send() -> void:
    if state.act("send"):
        _open_modal(reply_panel, compare_button)


func _on_compare() -> void:
    if state.act("compare"):
        _open_modal(compare_panel, title_continue_button)


func _on_compare_continue() -> void:
    _show_title()


func _show_title() -> void:
    _modal_active = false
    modal.visible = false
    dialogue.visible = false
    scene_layer.visible = false
    start_overlay.visible = false
    title_overlay.visible = true
    _refresh_scene_enabled()
    replay_button.grab_focus()


func _on_replay() -> void:
    state = Opening.new()
    _reset_dynamic_ui()
    _show_start()


func _reset_dynamic_ui() -> void:
    _intro_active = false
    _dialogue_lines = []
    _dialogue_index = 0
    _dialogue_done = Callable()
    dialogue.visible = false
    dialogue_name.text = ""
    dialogue_text.text = ""
    _hide_modals()
    title_overlay.visible = false
    background.texture = ARCHIVE_BG
    lan.visible = true
    lan.texture = LAN_SIDE
    lan.modulate = Color.WHITE
    bailu.visible = false
    bailu.texture = BAILU_SIDE
    bailu.modulate = Color.WHITE
    archive_hotspots.visible = true
    greenhouse_hotspots.visible = false
    _refresh_note_buttons()
    _refresh_greenhouse_buttons()
    _set_open_hand_visual(true)


func _show_start() -> void:
    _intro_active = false
    start_overlay.visible = true
    title_overlay.visible = false
    scene_layer.visible = false
    dialogue.visible = false
    _hide_modals()
    _refresh_scene_enabled()
    start_overlay.grab_focus()


func _start_demo() -> void:
    if not start_overlay.visible:
        return
    start_overlay.visible = false
    title_overlay.visible = false
    scene_layer.visible = true
    background.texture = ARCHIVE_BG
    lan.visible = true
    bailu.visible = false
    _set_pose(lan, LAN_SIDE)
    archive_hotspots.visible = true
    greenhouse_hotspots.visible = false
    _refresh_greenhouse_buttons()
    _intro_active = true
    _refresh_scene_enabled()
    _show_dialogue("岚", ["你这次醒得比上次快。", "让我猜猜……你会先看最后一句。"], Callable(self, "_finish_intro"))


func _finish_intro() -> void:
    _intro_active = false
    _refresh_scene_enabled()
    note_button.grab_focus()
