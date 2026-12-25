# TASK-007 · 开场 Demo 开发

**派给 DeepSeek Harness，B 级，已授权开始开发。** 在共享工作状态登记接单，直接实现并测试，无需再写提案。先读本文和 `godot/demo/opening_state.gd`。按需查 13 号第 2、3、5、6 节及 11 号试排。TASK-006 仍是独立候选。

## 交付

从仓库内 Godot 4.8 普通版按 F5 能完整玩一遍，从醒来到玩家亲手发现答复早于提问，出标题，可重玩。只做这一段。内部首次试演预计 5～7 分钟，玩家控制推进。

1. **007A 档案室到温室**。以 Control 为根，加可复用的中文对白框、三格纸和调查热点。岚先说「你这次醒得比上次快。」再预测最后一格。三格任开，分别写「先去温室。」「别让岚看见叶子。」「——上一次醒来的你」。首次展开时按上、中、下分别停笔抬眼、问「怎么了？」、推茶。可查看纸条、口袋、手册和 3/8 装置。读一格即可出门，门上标温室。进入后白露提醒积水，先翻采样册再问「你是来拿叶子的，还是来还叶子的？」显示同日重复和第 37 次借样。已摸口袋则直接取袋。
2. **007B 手与接收器**。接着完成，无需等待下一次派单。用静态前后图或清晰图示，点白露本人左手或右手，标明左右，握拳后显示「上次答复　左手」。让玩家主动发送本班询问，收到「左手」。点「对照单据」并排展示「答复生成　交班前」「本次发问　交班后」，不揭示缓存来源。白露隔墙喊「再来一遍！这回你站我这边看。」点继续出标题与「请再问我一次」，重玩创建新实例。

## 代码和文件边界

- 允许新增 `godot/demo/ui/`、`godot/demo/art/`、`godot/tests/test_demo_ui.gd` 及对应 UID、资源 .import；`godot/project.godot` 只改主场景及必要的窗口适配。更新 AI 工作状态和追加交接记录。不要提交 .godot 缓存或其他人的文件。
- 原图见仓库根 image。仅将实际使用的两张背景和角色姿势导出到 art，原图只读。试排带对白，不能直接当游戏背景。先用静态姿势切换；缺图用可辨认的临时图示并在交接标明。两张背景都须能看清出口或交互位置。避免拉伸、中文缺字、对白遮住热点。支持鼠标、键盘聚焦和确认。无外部依赖。
- Codex 负责 opening_state.gd 与 test_opening.gd，均只读。用 `var state = preload("res://demo/opening_state.gd").new()`。按钮调用 `state.act(action)`，返回 true 才刷新。读取 scene、first_fold、opened、pocket_seen、hand，不直接写字段。对白、纸条回看、踩水、手册、装置仅属表现层。回看不改首格。关闭遮罩时不可穿透点击。
- 动作顺序为 top/middle/bottom 任一 → 可选 pocket → leave → read_log → 若 scene 为 pocket 再 pocket → left/right → send → compare。end 时先展示比对结果，等确认再出标题。装置只显示八格亮三格，暂不揭晓归属。保留左右手二选一，空手实验待讨论。暂不做回放、存档、完整归档及结局。14 号身份备忘不进入游戏。

## 验收并交接

从仓库根运行

```powershell
$engine = 'G:\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe'
& $engine --headless --path godot --import
& $engine --headless --path godot --script res://tests/test_opening.gd
& $engine --headless --path godot --quit-after 10
node sim/run.js
```

实际点通两条路线，或用最小 UI 测试触发按钮验证。①只读署名直接走、晚摸袋、选左。②先读中格、提前摸袋、选右。两条都要收到左手、可对照、重玩不残留。检查 1280×720 与 1920×1080。无法实测的项目标未测。交接写文件、测试命令和结果、临时素材及阻塞；按范围本地提交。遇到状态接口问题保留复现步骤，交给 Codex。
