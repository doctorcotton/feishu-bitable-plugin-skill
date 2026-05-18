---
name: feishu-bitable-plugin
description: >-
  开发飞书多维表格插件：字段捷径 FaaS（formItems/resultType/execute、
  block-basekit-server-api）、边栏 React 插件（@lark-base-open/js-sdk）。
  边栏 UI 优先 @douyinfe/semi-ui。含授权、沙箱、SDK 索引与排错清单。
  在用户提到飞书多维表格插件、字段捷径、边栏插件、Base JS SDK、bitable 插件时使用。
  不用 lark-cli 读写表格数据（那是 lark-base skill）。
---

# 飞书多维表格插件开发

## 何时使用 / 何时不用

| 使用本 skill | 不要用本 skill |
|-------------|----------------|
| 开发字段捷径（FaaS） | 用 `lark-cli base +...` 建表、读写记录 |
| 开发边栏 React 插件 | 纯 OpenAPI / 服务端批处理表格 |
| `@lark-base-open/js-sdk` / `block-basekit-server-api` | 飞书开放平台非插件场景 |

## 插件类型路由

```
用户任务
  ├─ 字段级自动运行、formItems、execute、打包 zip → 字段捷径 FaaS
  └─ 侧边栏 UI、读写当前表、HTTPS 部署 → 边栏 React 插件
```

| 类型 | NPM | 运行环境 |
|------|-----|----------|
| 字段捷径 | `@lark-opdev/block-basekit-server-api` | Node **14.21.0** 沙箱 |
| 边栏 | `@lark-base-open/js-sdk` | 浏览器 + **HTTPS** URL |

## 硬性规则

### 字段捷径

1. `execute` 必须返回 `{ code, data?, msg? }`；**`resultType` 与 `data` 类型必须一致**。
2. 修改 `formItems` 的 key/组件或 `resultType` 后：**删除表格中已有字段捷径并重新创建**（平台缓存 schema）。
3. 外网只用 `context.fetch`；`basekit.addDomainList(['example.com'])` **只写域名**（无 `https://`、路径、端口）；**只调用一次**。
4. 沙箱禁用：`axios`、`got`、`bcrypt`、`moment`、`jsdom`、`sharp`、`crypto` 模块。
5. 向用户报错用 `FieldCode`，`msg` 仅内部日志。

**表单入参速查**

| 组件 | execute 入参 |
|------|-------------|
| Input | `string` |
| SingleSelect / Radio | `{ label, value }` |
| MultipleSelect | `{ label, value }[]` |
| FieldSelect | 随字段类型（附件为含 `tmp_url` 的数组等） |

### 边栏插件

1. `import { bitable } from '@lark-base-open/js-sdk'`；数据操作优先 **Field** 泛型。
2. **UI 优先 Semi**：`@douyinfe/semi-ui` + `@douyinfe/semi-icons`；**禁止**再引入 Ant Design / MUI 等第二套 UI 库。
3. 生产环境插件 URL 须 **HTTPS**（localhost 仅本地调试）。
4. 高级权限下 Table 级 `editable` 可能为 false，用 Record/Field 粒度查权限。

## SDK 入口

| 场景 | 核心 API |
|------|----------|
| 字段捷径 | `basekit.addField`, `basekit.addDomainList`, `field.t`, `FieldComponent`, `FieldType`, `FieldCode`, `AuthorizationType` |
| 边栏 | `bitable.base`, `table.getField<T>()`, `table.setCellValue`, `bitable.ui`, `bitable.bridge` |
| 官方文档 | https://lark-base-team.github.io/js-sdk-docs/zh/api/guide |

## 工作流

**字段捷径**

1. `git clone https://github.com/Lark-Base-Team/field-demo.git`
2. 配置根目录 `config.json`（`mockData` / `authorizations`）
3. `npm run start` + 侧边栏「字段捷径调试助手」→「调试字段」
4. `npm run pack` → 上传 `output/output.zip` → [上线表单](https://feishu.feishu.cn/share/base/form/shrcnwTXnFVAbMPOSeaOFwIAnbf)

**边栏**

1. Vite + React + `@lark-base-open/js-sdk` + Semi
2. 部署 HTTPS → 多维表格「自定义插件」填入 URL
3. 控制台调试

## 渐进阅读（按需打开 references）

| 任务 | 阅读 |
|------|------|
| 新建字段捷径、config.json、调试发布 | [field-shortcut-quickstart.md](references/field-shortcut-quickstart.md) |
| formItems / resultType / execute / fetch | [field-shortcut-dev.md](references/field-shortcut-dev.md) |
| 授权、限流、验签、i18n、重建字段 | [field-shortcut-advanced.md](references/field-shortcut-advanced.md) |
| 边栏模型、FieldType、Semi 规范 | [sidebar-plugin.md](references/sidebar-plugin.md) |
| Base/Table/Field/UI/Bridge API | [sdk-api-index.md](references/sdk-api-index.md) |

## 最小示例

**字段捷径**

```typescript
import { basekit, field, FieldCode, FieldComponent, FieldType } from "@lark-opdev/block-basekit-server-api";
const { t } = field;

basekit.addDomainList(["api.example.com"]);

basekit.addField({
  formItems: [{ key: "q", label: t("q"), component: FieldComponent.Input, validator: { required: true } }],
  resultType: { type: FieldType.Text },
  execute: async ({ q }) => ({ code: FieldCode.Success, data: String(q ?? "") }),
});
export default basekit;
```

**边栏（Semi + SDK）**

```tsx
import { bitable, FieldType } from "@lark-base-open/js-sdk";
import { Button, Select } from "@douyinfe/semi-ui";

const table = await bitable.base.getActiveTable();
const metas = await table.getFieldMetaListByType(FieldType.Text);
// <Select optionList={metas.map(m => ({ label: m.name, value: m.id }))} />
// <Button onClick={...}>执行</Button>
```

## Skill 安装位置

仓库：https://github.com/doctorcotton/feishu-bitable-plugin-skill  

```bash
git clone https://github.com/doctorcotton/feishu-bitable-plugin-skill.git
cd feishu-bitable-plugin-skill && bash scripts/install.sh
```

说明见 [README.md](README.md)。
