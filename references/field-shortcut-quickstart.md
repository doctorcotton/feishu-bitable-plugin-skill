# 字段捷径快速上手

## 是什么

「字段捷径」是多维表格**字段级**开放能力：用户添加字段后自动运行，无需单独配置自动化工作流。

- **公式版**：封装多维表格公式
- **FaaS 版**（本文档）：编写代码、调用第三方 API（`@lark-opdev/block-basekit-server-api`）

## 运行环境（线上）

| 项 | 值 |
|----|-----|
| Node.js | **14.21.0** |
| 单实例 | 1 核 1G |
| 超时 | 15 分钟 |
| 最大实例 | 40（按插件+租户隔离） |
| 并发上限 | 400 |

### 沙箱禁用库

无法在沙箱内使用：`axios`、`got`、`bcrypt`、`moment`、`jsdom`、`sharp`、`crypto`（Node 内置 crypto 模块）。

外网请求使用 `context.fetch`（语法同 node-fetch），不要用 axios。

## 项目结构

```bash
git clone https://github.com/Lark-Base-Team/field-demo.git
```

```text
├── config.json       # 本地调试（系统读取，代码不读）
├── package.json
├── src/index.ts      # 入口
└── tsconfig.json
```

## config.json

```json
{
  "authorizations": [],
  "domainList": [],
  "mockData": {}
}
```

| 字段 | 用途 |
|------|------|
| `mockData` | 模拟 `formItems` 用户输入；**key 必须与 formItems.key 完全一致**（区分大小写） |
| `authorizations` | 模拟授权，见 [field-shortcut-advanced.md](field-shortcut-advanced.md) |
| `domainList` | 一般不在此配置；用代码 `basekit.addDomainList()` |

### mockData 类型示例

| formItems 组件 | mockData 值类型 |
|----------------|-----------------|
| Input | `string` |
| SingleSelect / Radio | `{ "label": "...", "value": "..." }` |
| MultipleSelect | `[{ "label", "value" }, ...]` |
| FieldSelect(Number) | `number` |
| FieldSelect(Attachment) | 附件对象数组（含 `tmp_url` 等） |

## 最小骨架

```typescript
import {
  basekit,
  field,
  FieldCode,
  FieldComponent,
  FieldType,
} from "@lark-opdev/block-basekit-server-api";

const { t } = field;

basekit.addDomainList(["example.com"]); // 仅域名，无协议/路径/端口

basekit.addField({
  formItems: [
    {
      key: "inputKey",
      label: t("labelKey"),
      component: FieldComponent.Input,
      props: { placeholder: "..." },
      validator: { required: true },
    },
  ],
  resultType: { type: FieldType.Text },
  execute: async (formItemParams, context) => {
    const { inputKey } = formItemParams;
    return {
      code: FieldCode.Success,
      data: String(inputKey ?? ""),
    };
  },
});

export default basekit;
```

## 本地调试三步

1. `npm install && npm run start` 启动本地服务
2. 复制 [FaaS 字段捷径调试模板](https://feishu.feishu.cn/base/DiQXbSLkSaGmwUsHkfJcAscunlh)，安装侧边栏「**字段捷径调试助手**」
3. 在调试助手中打开面板、创建调试字段，点击「**调试字段**」触发 `execute`

注意：调试模式仅通过调试助手触发更新，**不会自动更新**；通常只生成第一行。

## 发布

```bash
npm run pack   # Node >= 14.21.0
# 上传 output/output.zip
```

上线：代码提交 GitHub，填写[多维表格捷径插件表单](https://feishu.feishu.cn/share/base/form/shrcnwTXnFVAbMPOSeaOFwIAnbf)。

## 示例分支

- `field-demo` / `feat-ocr`：附件输入 → Object 输出
- `field-demo` / `feat-attachment`：文本 URL → 附件输出

## 硬性提醒

修改 `formItems` 的 key、组件类型、`resultType` 后，**必须删除表格中已创建的字段捷径并重新创建**（平台会缓存旧 schema）。详见 [field-shortcut-advanced.md](field-shortcut-advanced.md)。
