# html-brief

`html-brief` 是一个 Agent Skill，用来把数据、实验记录、流程概念整理成单文件互动 HTML 报告。

它不是命令行二进制工具，而是一组规则和可复用模板。Agent 会读取 `templates/blocks/` 里需要的 block，把用户数据填入后输出一个包含内联 CSS/JS 的 HTML 文件。

## 目录结构

```text
.
├── SKILL.md
├── README.md
├── LICENSE
├── assets/
├── docs/
├── examples/
├── references/
├── scripts/
└── templates/
    └── blocks/
```

## 使用场景

- 实验结果报告
- 可搜索、排序、筛选的数据表
- 模型或数据处理流程图
- 二分类预测诊断：ROC、PR curve、可调阈值混淆矩阵
- 指标、混淆矩阵、训练时间线

## 验证

```bash
./scripts/validate.sh
```

此脚本会检查必要文件，并在系统有 Node.js 时对模板中的 JavaScript 做语法检查。
