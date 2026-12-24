'use strict';

/*
 * 《第零代观察者：错误手册》纸面原型 0.1 —— 逻辑回归模拟
 * 运行：node sim/run.js
 * 依赖：无（Node.js 18+）
 *
 * 本脚本验证：
 *  T1 预期两轮解法
 *  T2 不删记忆存不下回放
 *  T3 回放时刻错误
 *  T4 回放操作主控权限失败
 *  T5 关水阀积水 + 自己取证路线恢复
 *  T6 终端只有一条反证
 */

const fs = require('fs');
const path = require('path');

const scenario = JSON.parse(
  fs.readFileSync(path.join(__dirname, '..', 'data', 'scenario.json'), 'utf8')
);

const DAYS = scenario.loop.days;
const SLOTS = scenario.loop.slotsPerDay;
const CAPACITY = scenario.memory.capacity;
const COST = scenario.memory.costs;

function assert(condition, message) {
  if (!condition) throw new Error('断言失败：' + message);
}

function roomName(id) {
  const room = scenario.rooms.find((r) => r.id === id);
  return room ? room.name : id;
}

class World {
  constructor() {
    this.archive = [];
    this.logs = [];
    this.loop = 0;
    this.solved = false;
    this.terminalFailed = false;
    this.loopOver = false;
    this.nextLoop();
  }

  log(message) {
    let label;
    if (this.loopOver) {
      label = `第${this.loop}轮 轮末`;
    } else if (this.slot > SLOTS) {
      label = `第${this.loop}轮 第${this.day}天 结束`;
    } else {
      label = `第${this.loop}轮 第${this.day}天 第${this.slot}次`;
    }
    this.logs.push(`[${label}] ${message}`);
  }

  used() {
    return this.archive.reduce((sum, item) => sum + item.cost, 0);
  }

  free() {
    return CAPACITY - this.used();
  }

  findItem(id) {
    return this.archive.find((item) => item.id === id);
  }

  nextLoop() {
    assert(this.loopOver || this.loop === 0, '本轮尚未结束，不能进入下一轮');
    this.loopOver = false;
    this.loop += 1;
    this.day = 1;
    this.slot = 1;

    this.redLight = false;
    this.bellRung = false;
    this.blueKey = false;
    this.keyInserted = false;
    this.valveClosed = false;
    this.flooded = false;
    this.vaultOpen = false;
    this.pumpHeldByPlayer = false;
    this.pumpHeldByReplay = false;
    this.switchHeldByPlayer = false;
    this.terminalFailed = false;

    this.discovered = new Set();
    this.loopActions = [];

    this.log('—— 新一轮开始 ——');
    this.log(`记忆装置：已用 ${this.used()}/${CAPACITY}，可用 ${this.free()}`);
    for (const item of this.archive) {
      if (item.kind === 'actionTrace') {
        this.log(
          `回放预告：第${item.trace.day}天第${item.trace.slot}次 · ` +
            `${roomName(item.trace.room)} · ${item.trace.action}`
        );
      }
    }
    this.startDay();
  }

  startDay() {
    this.redLight = scenario.world.redLightDays.includes(this.day);
    this.log(this.redLight ? '警示灯亮起。' : '警示灯熄灭。');
  }

  act(action, room) {
    assert(!this.loopOver, '本轮已结束');
    const currentRoom = room || 'archive';

    this.pumpHeldByPlayer = false;
    this.pumpHeldByReplay = false;
    this.switchHeldByPlayer = false;

    for (const item of this.archive) {
      if (item.kind !== 'actionTrace') continue;
      if (item.sourceLoop >= this.loop) continue;
      if (item.trace.day !== this.day || item.trace.slot !== this.slot) continue;
      this.runReplay(item.trace);
    }

    this.runPlayerAction(action, currentRoom);
    this.loopActions.push({
      day: this.day,
      slot: this.slot,
      room: currentRoom,
      action
    });
    this.endSlot();
  }

  runReplay(trace) {
    if (trace.action === 'HOLD_PUMP') {
      this.pumpHeldByReplay = true;
      this.log('回放：过去的你出现在温室，按住排水泵。');
      return;
    }
    if (trace.action === 'HOLD_SWITCH') {
      this.log('回放：过去的你试图按住主控开关，但权限校验失败。');
    }
  }

  runPlayerAction(action, room) {
    switch (action) {
      case 'SEARCH_KEY':
        assert(room === 'greenhouse', '搜索花架必须在温室');
        if (!this.blueKey) {
          this.blueKey = true;
          this.log('你在花架最下层找到蓝钥匙。');
        } else {
          this.log('蓝钥匙已经在你手上。');
        }
        break;

      case 'TALK_BAILU':
        this.log(
          '白露：水阀别关，上次关了地下室全是水。岚总在档案室待到很晚；花架最下层那盆别碰。'
        );
        break;

      case 'TALK_LAN':
        this.log(this.lanDialogue());
        break;

      case 'HOLD_SWITCH':
        assert(room === 'control', '主控开关在控制室');
        if (!this.redLight) {
          this.log('主控开关没有反应。面板提示：仅在警示灯亮起时可操作。');
        } else {
          this.switchHeldByPlayer = true;
          this.discovered.add('P-R2');
          this.log('你在红灯亮起时按住主控开关。警报没有响。');
        }
        break;

      case 'HOLD_PUMP':
        assert(room === 'greenhouse', '排水泵在温室');
        this.pumpHeldByPlayer = true;
        this.log('你按住排水泵。');
        break;

      case 'INSERT_KEY':
        assert(room === 'vault', '钥匙孔在地下库');
        if (this.flooded) {
          this.log('地下库通道全是水，无法靠近闸门。');
        } else if (!this.blueKey) {
          this.log('你没有蓝钥匙。');
        } else {
          this.keyInserted = true;
          this.log('蓝钥匙插入锁孔，锁孔亮起。');
        }
        break;

      case 'CLOSE_VALVE':
        assert(room === 'greenhouse', '水阀在温室');
        this.valveClosed = true;
        this.log('你关闭了水阀。');
        break;

      case 'OPEN_VALVE':
        assert(room === 'greenhouse', '水阀在温室');
        this.valveClosed = false;
        this.log('你重新打开了水阀。');
        break;

      case 'WAIT':
        this.log('你等待本次行动结束。');
        break;

      default:
        throw new Error('未知动作：' + action);
    }
  }

  lanDialogue() {
    const hasLanMemory = this.archive.some((item) => item.owner === 'lan');
    if (this.loop === 1 && hasLanMemory) {
      return '岚：你看到我存的东西了？……别动那些记录。';
    }
    if (this.loop >= 2 && hasLanMemory) {
      return '岚：我的记录少了一条……想不起来是什么了。不过我记得你上一轮在温室待到钟声。';
    }
    if (this.loop >= 2 && !hasLanMemory) {
      return '岚：我们……是不是在哪见过？';
    }
    return '岚：第38版又改过。别问我哪两条对不上，我也在查。红灯亮的时候别去控制室——手册是这么写的。';
  }

  endSlot() {
    const bell = scenario.world.bell;
    if (this.day === bell.day && this.slot === bell.afterSlot) {
      this.bellRung = true;
      this.log('钟声响起。');

      const failures = [];
      if (!this.keyInserted) failures.push('蓝钥匙未插入');
      if (!this.switchHeldByPlayer) failures.push('控制室主控未被当前观察者按住');
      if (!(this.pumpHeldByPlayer || this.pumpHeldByReplay)) {
        failures.push('温室排水泵未被按住');
      }
      if (this.flooded) failures.push('通道积水');

      if (failures.length === 0) {
        this.vaultOpen = true;
        this.log('地下库闸门开启。');
      } else {
        this.log('闸门未开：' + failures.join('、'));
      }
    }

    this.slot += 1;
    if (this.slot > SLOTS) {
      this.endDay();
      if (this.day >= DAYS) {
        this.loopOver = true;
        this.log('本轮结束：世界即将重置。');
        return;
      }
      this.day += 1;
      this.slot = 1;
      this.startDay();
    }
  }

  endDay() {
    if (this.valveClosed && !this.flooded) {
      this.flooded = true;
      this.discovered.add('P-R4');
      this.log('水阀整日关闭。地下库通道开始积水。');
    }

    const save = scenario.npcs.lan.save;
    if (this.loop === save.loop && this.day === save.afterDay) {
      this.lanSave();
    }
  }

  lanSave() {
    if (this.archive.some((item) => item.owner === 'lan')) return;
    const items = scenario.npcs.lan.save.items;
    for (const item of items) {
      this.archive.push({
        id: item.id,
        kind: 'conclusion',
        cost: item.cost,
        owner: 'lan',
        createdAtLoop: this.loop,
        rule: item.rule,
        tag: item.tag,
        text: item.text
      });
    }
    this.log(
      `记忆装置在夜间被写入 3 条记录（${items.reduce(
        (sum, item) => sum + item.cost,
        0
      )} 单位，未登记）。`
    );
  }

  deleteItem(id) {
    const index = this.archive.findIndex((item) => item.id === id);
    if (index < 0) return { ok: false, reason: `没有 ${id}` };
    const [item] = this.archive.splice(index, 1);
    this.log(`删除记忆：${item.id}（${item.cost} 单位）`);
    return { ok: true, item };
  }

  storeTrace(day, slot, action) {
    assert(this.loopOver, '只有轮末才能保存行动轨迹');
    if (!scenario.replay.supportedPlayerActions.includes(action)) {
      return { ok: false, reason: '该动作不能被记录为回放' };
    }
    if (
      this.archive.filter((item) => item.kind === 'actionTrace').length >=
      scenario.memory.maxActionTraces
    ) {
      return { ok: false, reason: '只能保留 1 段行动轨迹，需先删除旧的' };
    }
    const match = this.loopActions.find(
      (a) => a.day === day && a.slot === slot && a.action === action
    );
    if (!match) {
      return { ok: false, reason: `本轮第${day}天第${slot}次没有执行 ${action}` };
    }
    if (this.free() < COST.actionTrace) {
      return {
        ok: false,
        reason: `容量不足：需要 ${COST.actionTrace}，可用 ${this.free()}`
      };
    }

    const item = {
      id: `T-${this.loop}-${day}-${slot}`,
      kind: 'actionTrace',
      cost: COST.actionTrace,
      owner: 'player',
      createdAtLoop: this.loop,
      sourceLoop: this.loop,
      trace: { day, slot, room: match.room, action }
    };
    this.archive.push(item);
    this.log(
      `保存行动轨迹：第${day}天第${slot}次 · ${roomName(match.room)} · ${action}（${COST.actionTrace} 单位）`
    );
    return { ok: true, item };
  }

  storeConclusion(id) {
    assert(this.loopOver, '只有轮末才能保存反证');
    const def = scenario.playerConclusions.find((p) => p.id === id);
    if (!def) return { ok: false, reason: '未知反证' };
    if (!this.discovered.has(id)) {
      return { ok: false, reason: '本轮没有获得这条反证' };
    }
    if (this.archive.some((item) => item.id === id && item.owner === 'player')) {
      return { ok: false, reason: '这条反证已经保存' };
    }
    if (this.free() < def.cost) {
      return { ok: false, reason: `容量不足：需要 ${def.cost}，可用 ${this.free()}` };
    }

    const item = {
      id,
      kind: 'conclusion',
      cost: def.cost,
      owner: 'player',
      createdAtLoop: this.loop,
      rule: def.rule,
      tag: def.tag,
      text: def.text
    };
    this.archive.push(item);
    this.log(`保存反证：${def.text}（${def.cost} 单位）`);
    return { ok: true, item };
  }

  terminal(selectedIds) {
    if (!this.vaultOpen) return { ok: false, reason: '闸门尚未开启' };
    if (this.terminalFailed) return { ok: false, reason: '本轮校验已失败' };

    const items = selectedIds
      .map((id) => this.findItem(id))
      .filter((item) => Boolean(item));

    if (items.length !== 2) {
      return { ok: false, reason: '需要恰好两条已保存的反证' };
    }
    if (!items.every((item) => item.kind === 'conclusion' && item.tag === 'refutes')) {
      return { ok: false, reason: '所选内容不是反证' };
    }
    const rules = [...new Set(items.map((item) => item.rule))];
    if (rules.length !== 2) {
      return { ok: false, reason: '两条反证必须针对不同规则' };
    }

    const expected = scenario.falseRules;
    if (
      rules.length === expected.length &&
      expected.every((rule) => rules.includes(rule))
    ) {
      this.solved = true;
      this.log('校验通过：手册第2条、第4条被反证推翻。');
      return { ok: true };
    }

    this.terminalFailed = true;
    this.log('校验失败：地下库终端锁定。本轮仍会结束，下一轮可再试。');
    return { ok: false, reason: '反证与手册错误规则不匹配' };
  }
}

// ---------- 测试用动作脚本 ----------

function playLoop1(world, options = {}) {
  const {
    closeValveDay1 = false,
    holdPumpSlot = 4,
    traceSwitch = false,
    deleteBellNote = false,
    deleteAllLan = false
  } = options;

  // 第 1 天
  world.act('SEARCH_KEY', 'greenhouse');
  world.act('TALK_BAILU', 'greenhouse');
  world.act('TALK_LAN', 'archive');
  world.act(closeValveDay1 ? 'CLOSE_VALVE' : 'WAIT', 'greenhouse');
  world.act('WAIT', 'quarters');

  // 第 2 天
  world.act('HOLD_SWITCH', 'control');
  world.act('WAIT', 'archive');
  world.act(holdPumpSlot === 3 ? 'HOLD_PUMP' : 'WAIT', 'greenhouse');
  if (traceSwitch) {
    world.act('HOLD_SWITCH', 'control');
  } else if (holdPumpSlot === 4) {
    world.act('HOLD_PUMP', 'greenhouse');
  } else {
    world.act('WAIT', 'archive');
  }
  world.act('WAIT', 'archive');

  // 第 3 天
  world.act('TALK_LAN', 'quarters');
  if (deleteAllLan) {
    for (const id of ['LAN-1', 'LAN-2', 'LAN-3']) {
      world.deleteItem(id);
    }
  } else if (deleteBellNote) {
    world.deleteItem('LAN-3');
  }
  world.act('WAIT', 'archive');
  world.act('WAIT', 'archive');
  world.act('WAIT', 'archive');
  world.act('WAIT', 'archive');
}

function playLoop2UntilGate(world, options = {}) {
  const { slot4 = 'HOLD_SWITCH' } = options;

  // 第 1 天
  world.act('SEARCH_KEY', 'greenhouse');
  world.act('INSERT_KEY', 'vault');
  world.act('WAIT', 'archive');
  world.act('WAIT', 'archive');
  world.act('WAIT', 'archive');

  // 第 2 天（到钟声结算为止）
  world.act('TALK_LAN', 'archive');
  world.act('WAIT', 'archive');
  world.act('WAIT', 'archive');
  world.act(slot4, slot4 === 'HOLD_SWITCH' ? 'control' : 'greenhouse');
}

// ---------- 测试 ----------

const results = [];
let intendedWorld = null;

function test(name, fn) {
  try {
    fn();
    results.push({ name, ok: true });
  } catch (error) {
    results.push({ name, ok: false, error: error.message });
  }
}

test('T1 预期两轮解法：删钟声记录、存回放、用两条反证通关', () => {
  const world = new World();
  playLoop1(world, { deleteBellNote: true });
  assert(world.loopOver, '第 1 轮应结束');
  assert(world.used() === 4, `删除钟声记录后应占 4 单位，实际 ${world.used()}`);

  const saved = world.storeTrace(2, 4, 'HOLD_PUMP');
  assert(saved.ok, saved.reason);
  assert(world.used() === 9, `保存回放后应占 9 单位，实际 ${world.used()}`);

  world.nextLoop();
  assert(
    world.loop === 2 && world.day === 1 && world.slot === 1,
    '应进入第 2 轮第 1 天第 1 次行动'
  );
  playLoop2UntilGate(world);
  assert(world.vaultOpen, '闸门应开启');
  assert(
    world.logs.some((line) => line.includes('我的记录少了一条')),
    '岚保有部分记忆时应认出玩家'
  );

  const submitted = world.terminal(['LAN-1', 'LAN-2']);
  assert(submitted.ok, submitted.reason);
  assert(world.solved, '应校验通过');
  intendedWorld = world;
});

test('T2 容量不足：不删记忆存不下回放；删除后可存', () => {
  const world = new World();
  playLoop1(world, {});
  assert(world.loopOver, '第 1 轮应结束');
  assert(world.used() === 6, `岚的记录应占 6 单位，实际 ${world.used()}`);

  const failed = world.storeTrace(2, 4, 'HOLD_PUMP');
  assert(!failed.ok, '容量不足时不应允许保存回放');
  assert(/容量不足/.test(failed.reason), `应提示容量不足，实际：${failed.reason}`);

  const deleted = world.deleteItem('LAN-3');
  assert(deleted.ok, '应能删除岚的钟声记录');
  const retried = world.storeTrace(2, 4, 'HOLD_PUMP');
  assert(retried.ok, retried.reason);
  assert(world.used() === 9, `重试后应占 9 单位，实际 ${world.used()}`);
});

test('T3 回放时刻错误：钟声时没有按住排水泵，闸门不开', () => {
  const world = new World();
  playLoop1(world, { holdPumpSlot: 3, deleteBellNote: true });
  assert(world.loopOver, '第 1 轮应结束');

  const saved = world.storeTrace(2, 3, 'HOLD_PUMP');
  assert(saved.ok, saved.reason);

  world.nextLoop();
  playLoop2UntilGate(world);
  assert(!world.vaultOpen, '错误时刻的回放不应打开闸门');
  assert(
    world.logs.some((line) => line.includes('温室排水泵未被按住')),
    '应提示排水泵未被按住'
  );
});

test('T4 回放主控开关：权限校验失败，闸门不开', () => {
  const world = new World();
  playLoop1(world, { traceSwitch: true, deleteBellNote: true });
  assert(world.loopOver, '第 1 轮应结束');

  const saved = world.storeTrace(2, 4, 'HOLD_SWITCH');
  assert(saved.ok, saved.reason);

  world.nextLoop();
  playLoop2UntilGate(world, { slot4: 'HOLD_PUMP' });
  assert(!world.vaultOpen, '回放体不能操作主控开关，闸门不应打开');
  assert(
    world.logs.some((line) => line.includes('权限校验失败')),
    '应出现权限校验失败日志'
  );
});

test('T5 关闭水阀：次日积水；改走自己取证路线可在下一轮通关', () => {
  const world = new World();
  playLoop1(world, { closeValveDay1: true, deleteAllLan: true });
  assert(world.flooded, '第 2 天应已积水');
  assert(!world.vaultOpen, '积水时闸门不应开启');
  assert(world.used() === 0, '删除岚全部记录后应为 0');

  const trace = world.storeTrace(2, 4, 'HOLD_PUMP');
  assert(trace.ok, trace.reason);
  const r2 = world.storeConclusion('P-R2');
  assert(r2.ok, r2.reason);
  const r4 = world.storeConclusion('P-R4');
  assert(r4.ok, r4.reason);
  assert(world.used() === 9, `自己取证 + 回放应占 9 单位，实际 ${world.used()}`);

  world.nextLoop();
  assert(!world.flooded, '新一轮积水应清除');
  playLoop2UntilGate(world);
  assert(world.vaultOpen, '新一轮闸门应开启');
  assert(
    world.logs.some((line) => line.includes('我们……是不是在哪见过')),
    '岚失去全部记录后不应再认出玩家'
  );

  const submitted = world.terminal(['P-R2', 'P-R4']);
  assert(submitted.ok, submitted.reason);
  assert(world.solved, '自己取证路线应通关');
});

test('T6 只保存一条反证：闸门开启但终端校验失败', () => {
  const world = new World();
  playLoop1(world, { deleteAllLan: true });
  assert(world.loopOver, '第 1 轮应结束');

  const trace = world.storeTrace(2, 4, 'HOLD_PUMP');
  assert(trace.ok, trace.reason);
  const r2 = world.storeConclusion('P-R2');
  assert(r2.ok, r2.reason);
  assert(world.used() === 7, `应占 7 单位，实际 ${world.used()}`);

  world.nextLoop();
  playLoop2UntilGate(world);
  assert(world.vaultOpen, '闸门应开启');

  const submitted = world.terminal(['P-R2']);
  assert(!submitted.ok, '只有一条反证不应通过');
  assert(!world.solved, '不应通关');
  assert(
    submitted.reason.includes('恰好两条'),
    `应提示需要两条反证，实际：${submitted.reason}`
  );
});

// ---------- 输出 ----------

console.log('=== T1 预期解法的完整日志 ===');
if (intendedWorld) {
  for (const line of intendedWorld.logs) console.log(line);
} else {
  console.log('（T1 未通过，无日志）');
}

console.log('\n=== 测试结果 ===');
for (const result of results) {
  console.log(
    `${result.ok ? 'PASS' : 'FAIL'}  ${result.name}` +
      (result.ok ? '' : `\n      ${result.error}`)
  );
}

const failed = results.filter((result) => !result.ok);
console.log(`\n通过 ${results.length - failed.length}/${results.length}`);
if (failed.length > 0) {
  process.exitCode = 1;
}
