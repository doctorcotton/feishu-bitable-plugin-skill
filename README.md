# feishu-bitable-plugin-skill

跨 Agent 通用的**飞书多维表格插件开发** Agent Skill（字段捷径 FaaS + 边栏 React 插件 + Base JS SDK）。

仓库地址：https://github.com/doctorcotton/feishu-bitable-plugin-skill

**不是**用 `lark-cli` 读写表格数据——那是 `lark-base` skill 的职责。

## 获取

```bash
git clone https://github.com/doctorcotton/feishu-bitable-plugin-skill.git
cd feishu-bitable-plugin-skill
bash scripts/install.sh
```

建议克隆到固定目录，例如 `~/skills/feishu-bitable-plugin-skill`，便于各 Agent 通过 symlink 发现。

## 安装到 Agent

`scripts/install.sh` 会将**本仓库根目录**链到：

- `~/.cursor/skills/feishu-bitable-plugin`
- `~/.claude/skills/feishu-bitable-plugin`
- `~/.codex/skills/feishu-bitable-plugin`

无论仓库克隆在哪，安装脚本都会根据自身路径解析仓库根目录，无需硬编码 `~/skills/...`。

## 使用

| 工具 | 方式 |
|------|------|
| Cursor / Claude Code / Codex | 安装后通常自动发现 `~/.*/skills/feishu-bitable-plugin` |
| 任意 Agent | 在对话中 `@/path/to/feishu-bitable-plugin-skill/SKILL.md` |
| 人工查阅 | 打开本仓库 `references/` 下的速查文档 |

## 维护

1. 在本仓库修改 `SKILL.md` 或 `references/`
2. `git commit` / `git push`
3. 已安装 symlink 的机器无需重新安装，改动即时生效

## 结构

```text
SKILL.md              # 入口（路由 + 硬性规则）
references/           # 按需阅读的详细速查
scripts/install.sh    # 安装 symlink 到各 Agent
```

## 官方资源

- 字段捷径模板：https://github.com/Lark-Base-Team/field-demo
- Base JS SDK 文档：https://lark-base-team.github.io/js-sdk-docs/zh/api/guide
- 字段捷径上线表单：https://feishu.feishu.cn/share/base/form/shrcnwTXnFVAbMPOSeaOFwIAnbf

## License

MIT
