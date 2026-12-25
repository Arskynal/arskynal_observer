# AI 工作状态

最近更新　2026-12-25 22:05（DeepSeek Harness）

## 已完成 · TASK-007 · DeepSeek Harness

**TASK-007A 与 TASK-007B 已完成。** 主场景为 `res://demo/ui/opening_demo.tscn`，从仓库内 Godot 4.8 按 F5 可完整玩到标题并重玩。详细命令与结果见 [交接记录](AI-交接记录.md) 的 TASK-007 条目。

### 接单登记
- 任务编号：TASK-007A / TASK-007B
- 执行者：DeepSeek Harness
- 开始时间：2026-12-25 21:45
- 允许修改：`godot/demo/ui/`、`godot/demo/art/`、`godot/tests/test_demo_ui.gd`、`godot/project.godot`（主场景与窗口适配）、`docs/AI-工作状态.md`、`docs/AI-交接记录.md`
- 禁止修改：`godot/demo/opening_state.gd`、`godot/tests/test_opening.gd`、`docs/06`～`docs/15`、v0.1 基线、原 `image/`
- 当前状态：已完成（2026-12-25 22:05）

### 交付摘要
- 主场景：`godot/demo/ui/opening_demo.tscn`；启动黑屏，点击或任意键醒来。
- 007A：档案室对白、三格纸条、手册 / 口袋 / 3/8 装置、温室入口、白露积水提醒、采样册与第 37 次借样。
- 007B：白露左右手（按她本人左右）、静态握拳图、主动发送本班询问、接收「左手」、对照单据；对照后白露隔墙喊「再来一遍！这回你站我这边看。」，继续出标题；重玩创建新状态实例。
- 验收：`--headless --import` 通过；`test_opening.gd` 12/12；`sim/run.js` 6/6；`test_demo_ui.gd` 3 个场景 0 失败（含两条要求路线，1280×720 与 1920×1080 均跑）；主场景无界面启动两分辨率均通过。窗口抓屏检查过 1280×720 / 1920×1080，临时截图已清理。
- 已知简化：手部为临时图示；角色只做四视角裁切与静态姿势切换，无眼口差分；无音效；推茶用姿势切换与台词表现，未做独立茶水动画；13 号可选的「把未展开下格给岚看」未做。详见交接记录。

[14 身份候选](14-第零代观察者身份候选.md) 仅供以后讨论，不进入 Demo。

## 已确认的画面与交互方向

采用 **2D 第一人称场景探索 + 动态立绘**。玩家从观察者视角调查房间，与岚、白露交谈。交互细节和动画实现仍待试玩。首版无需玩家全身行走素材或 3D 模型。

- 角色参考见 [白露四视角](../image/白露四视角立绘1_chatgpt.png)、[岚四视角](../image/岚四视角立绘1_chatgpt.png)、[白露表情](../image/白露九宫格表情集-2.png)、[岚表情](../image/岚表情设定集.png)。原图位于仓库根目录 image，尚未导入 Godot。
- 两组四视角有透明背景。两张九宫格为白底，头颈角度、手势随表情变化，适合作为情绪参考或整幅头像切换。局部动画需另备同姿势的眼、口差分。
- 建议先做一段从桌前看岚、展开纸条、走进温室找白露的短试演。档案室和温室各用一张无人背景，纸条、手部和可点物件独立呈现。先验证玩家能否自然找到温室，再决定是否增加复杂动画。

- [场景试排与制作清单](11-第一人称探索与动态立绘.md) 已含两张无人背景和两张静态试排。先验证档案室到温室的交互，完整剧情见 [四轮导读](10-v0.2完整故事流程与分支说明.md)。

## 前期评审

- TASK-005 · Codex · 四轮故事与分支验收草案；DeepSeek Harness 已读 08/09 并追加评审（见 AI-交接记录 REVIEW-TASK-005），等待 Codex/用户处理。故事供评审，尚未写入游戏。
- 用户已确认：先用 2D 低成本验证；效果好，后续作品再考虑 3D。
- 上一任务 TASK-004 已由 DeepSeek Harness 完成，仓库已改为英文路径。

## 基线

- `docs/01`～`docs/05`、`data/scenario.json`、`sim/run.js` 均已存在。
- `sim/run.js` 六个回归测试通过（6/6），视为 v0.1 逻辑基线；核心规则冻结，未经用户或 Codex 确认不修改。
- Git：`main` 分支，`origin` = `https://github.com/Arskynal/arskynal_observer.git`；本轮为本地提交，远端状态以 Git 实查为准。
- 仓库路径：`G:\projects\gen0_observer`。
- v0.2 设计稿在 docs/08、09。Godot 开场逻辑在 godot/demo/，待接 UI。v0.1 的 6 项通过不代表新故事已实现。
- 技术方向（用户 2026-12-25 确认）：先用 2D 低成本测试，后续作品再考虑 3D。

## 文件所有权（当前）

| 范围 | 所有者 | 说明 |
|---|---|---|
| `docs/05-AI协作规范与通信流程.md` | 协作规则 | 长期规则，不随意改 |
| `sim/run.js`、`data/scenario.json` | 逻辑基线（冻结） | 改核心规则需用户/Codex 确认 |
| `docs/01`～`docs/04` | 已完成基线 | 小范围修订需说明 |
| `docs/06-重构架构方案-归档协议.md` | 提案（待确认） | v0.2 架构提案；不改 v0.1 |
| `docs/07-v0.2开场方案与待选方向.md` | DeepSeek Harness | 开场评审稿；Codex 意见见 09 |
| `.gitignore` | DeepSeek Harness | 忽略 OS/编辑器/密钥/Node/Python/Godot 生成物 |
| `docs/AI-工作状态.md` | DeepSeek Harness | 只做小范围更新 |
| `docs/AI-交接记录.md` | DeepSeek Harness | 只追加历史记录 |
| 远端 `origin` | Arskynal/arskynal_observer | 已推送 `main`；认证正常 |
| `godot/` | 共享，按任务分配 | 按 TASK-007 分工，外部副本仅作备份 |
| `docs/08`、`docs/09` | Codex | 故事评审稿及分支验收，反馈追加到交接记录 |

## 后续待讨论（不阻塞 TASK-007）

1. Codex/用户查看 DeepSeek Harness 的 REVIEW-TASK-005，优先处理空归档/无 T、走廊分支、记忆泄漏、数字负担。
2. 故事方向确认后，先做 2D 纸面试演/竖切片：开场与“两个证人”；玻璃两侧/回放；最后再做第三、四轮和三个结局。
3. TASK-006 仍为候选；若派发，先登记执行者与文件范围，并补充 S07～S10 案例。
4. 外部需求文档继续在原路径使用。
