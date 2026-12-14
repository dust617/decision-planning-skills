# Decision Planning Skills · 决策参谋与需求规划

Three independent [Agent Skills](https://agentskills.io/) for choosing a direction, clarifying requirements and resuming work across sessions. Chinese instructions, bilingual discovery descriptions. No plugin, API key or background service required.

## 安装

通过 [Skills CLI](https://github.com/vercel-labs/skills) 全局安装整套，在提示中选择客户端：

```sh
npx skills add dust617/decision-planning-skills -g --skill "*"
```

只想装参谋，把 `"*"` 换成 `strategic-advisor`。只在当前项目用，去掉 `-g`。已有同名技能时先比对，避免覆盖自己的修改。

指定客户端可追加 `-a codex opencode claude-code`。运行 `npx skills list -g` 检查安装，再在客户端的技能列表中确认。手动安装时，把 [`skills/`](skills/) 里的三个子目录放进客户端的技能目录（例如 Codex 和 OpenCode 都能读取 `~/.agents/skills/`），确保每个子目录下直接有 `SKILL.md`。

## 用法

用自然语言说当前的难题。三个技能各自可以单用，不需要记流程或切换模式。

| 你现在想做什么 | 比如这样说 | 对应技能 |
|---|---|---|
| 找方向 | 最近特别忙，想招人又想换方向，帮我看看我真正卡在哪。 | [战略参谋](skills/strategic-advisor/SKILL.md) |
| 旧项目纠偏 | 在这个项目里，对照当初的目标和实际实现，判断该继续、缩小还是停。先只看，不改。 | [战略参谋](skills/strategic-advisor/SKILL.md) |
| 澄清新需求 | 已决定只做本机两表对账。帮我找边界，给一个能验收的小例子。 | [需求守门](skills/intent-guard/SKILL.md) |
| 跨天跟进 | 用刚才确认的结果建跟踪文件，今天只建档，明天接着做。 | [文件规划](skills/planning-with-files-zh/SKILL.md) |

OpenCode V2 可直接点名 `@strategic-advisor`、`@intent-guard`、`@planning-with-files-zh`。自动选择由当前模型决定。遇到重要决策，希望确保使用参谋时可以直接点名。

**一个判断好坏的办法：** 拿过去一个中途放弃的项目，只给立项时已有的材料。先问普通助手，再问参谋。比较两份答案有没有提前找到当时可验证、足以改变决定的事实。只换了口吻，就没有增加价值。

## 交接规则

参谋给的是建议。用户选定后，需求守门只补影响交付的缺口；用户明确的取舍优先于任何建议。需要续做时，计划记目标和验收，发现记证据和未知，进度记实际做到了哪里。临时咨询在聊天里结束。

例：参谋建议先统一数据源，但你决定保留两张表，就按“两表只读比对”澄清。守门曾建议去空格，但你要求原文匹配，就不能把去空格写进实施计划。

## 旧项目纠偏示例

目标是让售后逾期率低于 5%。两周导出耗时从 21 秒缩短到 3 秒，逾期从 14 单变成 21 单。要不要上消息队列？

> 先核实分母：14/100 和 21/150 都是 14%。性能改善了，逾期率没有改善。文档说按承诺日排，代码却按创建时间倒排。这个冲突值得查，但不能据此认定根因。先拿逐单明细和实际跟进记录，比较同样处理能力下两种顺序的结果，再决定是否改动。

[可复现的试题与测试说明](tests/README.md) 包含同一会话的三轮交接、缺少原始目标、只有汇总数据等情况。

## 依赖与来源

三个技能均可单独使用。参谋和需求守门是纯 Markdown。文件规划默认只依赖项目文件；完整模板和 Bash / PowerShell 7 脚本为可选工具。该适配版不注册自动钩子，不读取其他客户端的聊天历史。

- `intent-guard` 基于 [dust617/intent-guard](https://github.com/dust617/intent-guard) V4.3.3，调整了提问、交接和复核方式。
- `planning-with-files-zh` 基于 [OthmanAdi/planning-with-files](https://github.com/OthmanAdi/planning-with-files) 2.38.0 中文版，沿用三文件约定，精简了正文和建档流程，复用模板并调整检查脚本。
- 方法参考：[CE Ideate](https://github.com/EveryInc/compound-engineering-plugin/tree/main/skills/ce-ideate)、[Office Hours](https://github.com/garrytan/gstack/tree/main/office-hours)、[Decide](https://github.com/menkesu/awesome-pm-skills/tree/main/skills/decide)、[Drift Check](https://github.com/kish21/product-playbook/tree/master/commands/drift-check)。

[MIT License](LICENSE) · 各子目录保留对应的许可与版权声明。
