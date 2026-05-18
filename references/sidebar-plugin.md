# 边栏插件开发

## 是什么

边栏插件在多维表格**右侧插件面板**运行，用 Web 技术扩展交互能力。部署在任意 HTTPS（或本地调试）地址，在「自定义插件」中填入 URL 即可运行。

## 注册与调试

1. 打开多维表格 → **插件** → **自定义插件** → **+ 新增插件**
2. 填入插件运行地址（须 **HTTPS**；本地可用 localhost 调试）
3. 浏览器控制台查看日志

模板：Fork [Lark-Base-Team](https://github.com/Lark-Base-Team) 官方示例，或自建 Vite + React + SDK。

```bash
npm i -S @lark-base-open/js-sdk
# 或 yarn add @lark-base-open/js-sdk
```

## 数据模型

```text
Base（多维表格实例）
 └── Table（数据表，数据源）
      ├── Field（列 / 字段类型决定单元格结构）
      ├── Record（行）
      └── View（展示：顺序、筛选、分组）
           └── Cell（单元格，推荐经 Field 操作）
```

**推荐**：从 `Field` 维度读写，TypeScript 类型提示最完整。

## FieldType 枚举（边栏 / SDK）

| 值 | 类型 |
|----|------|
| 1 | Text 多行文本 |
| 2 | Number |
| 3 | SingleSelect |
| 4 | MultiSelect |
| 5 | DateTime |
| 7 | Checkbox |
| 11 | User |
| 13 | Phone |
| 15 | Url |
| 17 | Attachment |
| 18 | SingleLink |
| 19 | Lookup |
| 20 | Formula |
| 21 | DuplexLink |
| 22 | Location |
| 23 | GroupChat |
| 1001–1005 | CreatedTime / ModifiedTime / CreatedUser / ModifiedUser / AutoNumber |
| 99001–99005 | Barcode / Progress / Currency / Rating / Email |

## 常用 API 片段

```typescript
import { bitable, FieldType, type ICurrencyField, type ICurrencyFieldMeta } from "@lark-base-open/js-sdk";

// 当前表
const table = await bitable.base.getActiveTable();

// 按类型列字段
const metas = await table.getFieldMetaListByType<ICurrencyFieldMeta>(FieldType.Currency);

// 强类型字段实例
const field = await table.getField<ICurrencyField>(fieldId);
const code = await field.getCurrencyCode();
await field.setCurrencyCode(newCode);

// 读写单元格
await table.setCellValue(fieldId, recordId, value);
const value = await table.getCellValue(fieldId, recordId);

// 分页读记录（单次最多 5000）
const { records, pageToken } = await table.getRecords({ pageSize: 500, pageToken });

// 选区
const selection = await bitable.base.getSelection();

// UI
await bitable.ui.showToast({ toastType: "success", message: "完成" });
await bitable.ui.switchToTable(tableId);
```

## Semi UI 规范（必须遵守）

边栏插件 UI **优先使用 Semi Design**，不要引入 Ant Design、MUI、Chakra 等第二套组件库。

### 依赖

```bash
npm i @douyinfe/semi-ui @douyinfe/semi-icons
```

### 推荐组件

| 场景 | 组件 |
|------|------|
| 页面分区 | `Layout`、`Card` |
| 表单配置 | `Form`、`Form.Input`、`Form.Select` |
| 字段/表选择 | `Select`（`optionList` / `onChange`） |
| 操作 | `Button`、`Dropdown` |
| 多步骤 | `Tabs`、`Steps` |
| 反馈 | `Banner`、`Toast`（或 SDK `bitable.ui.showToast`）、`Modal` |
| 文本 | `Typography`、`Tag` |
| 图标 | `@douyinfe/semi-icons` |

### 字段选择器模式

```tsx
import { Select } from "@douyinfe/semi-ui";

const options = metas.map((m) => ({ label: m.name, value: m.id }));

<Select
  placeholder="选择字段"
  optionList={options}
  onChange={(value) => setFieldId(String(value))}
  style={{ width: "100%" }}
/>
```

### 样式原则

1. 优先 Semi 组件 `style` / `className` props
2. 需要主题微调时，局部覆盖 `.semi-*`（避免全局污染）
3. 保持与多维表格浅色面板一致的间距与字号

### 反模式

- 混用多套 UI 库导致包体积与风格分裂
- 用原生 `<select>` 替代 Semi `Select`（除非极简 POC）
- 边栏内请求非 HTTPS 生产 API（混合内容被拦截）

## Bridge 常用能力

```typescript
const bridge = bitable.bridge;
await bridge.setData("key", { foo: 1 });
const data = await bridge.getData("key");
const theme = await bridge.getTheme();
const url = await bridge.getBitableUrl({ tableId, viewId, recordId });
```

## 权限注意

高级权限下 `base.getPermission({ entity: Table, action: editable })` 可能为 `false`，应改用 Record / Field / View 粒度检查。详见 [sdk-api-index.md](sdk-api-index.md)。
