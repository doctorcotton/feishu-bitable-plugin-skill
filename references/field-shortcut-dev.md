# 字段捷径开发速查

## formItems 组件 ↔ execute 入参

| 组件 | execute 入参类型 | 常用 props |
|------|------------------|------------|
| `FieldComponent.Input` | `string` | `placeholder` |
| `FieldComponent.SingleSelect` | `{ label, value }` | `options: {label,value}[]` |
| `FieldComponent.MultipleSelect` | `{ label, value }[]` | `options`（必填） |
| `FieldComponent.Radio` | `{ label, value }` | `options`（选项 <5 个时适用） |
| `FieldComponent.FieldSelect` | 取决于所选字段类型 | `supportType: FieldType[]`，`mode: 'single'` |

### FieldSelect 支持的字段类型

`Text`、`Number`、`Url`、`SingleSelect`、`MultiSelect`、`Attachment`、`Checkbox`、`DateTime`。

### FieldSelect 常见返回值

| 字段类型 | 入参形态 |
|----------|----------|
| Attachment | `[{ name, size, type, tmp_url, ... }]` |
| Number | `number` |
| Text | 文本值数组（含 mention/url 等） |

### 公共配置

- `validator.required`：必填
- `tooltips`：表单帮助说明
- `defaultValue`：默认值
- `label`：使用 `t('i18nKey')`，不要硬编码（配合 `i18n.messages`）

## resultType ↔ execute.data

**必须一致**，否则无法写回多维表格。

| resultType | data 类型 | 要点 |
|------------|-----------|------|
| `FieldType.Text` | `string` | |
| `FieldType.Number` | `number` | |
| `FieldType.Attachment` | 见下方附件结构 | 最多 5 个，单个 ≤10M，URL 须公网可访问 |
| `FieldType.SingleSelect` | `string` | 选项**文案** |
| `FieldType.MultiSelect` | `string[]` | 选项文案数组 |
| `FieldType.DateTime` | `number` | **毫秒**时间戳 |
| `FieldType.Checkbox` | `boolean` | |
| `FieldType.Object` | `Record<string, unknown>` | 见 Object 规则 |

### 附件返回结构

```typescript
data: [
  {
    name: "file.png",           // 须含后缀
    content: "https://...",   // 可 HTTP GET 的公网 URL
    contentType: "attachment/url",
    width?: number,
    height?: number,
  },
];
```

### Object 返回规则

`extra.properties` 中：

- **必须**有一项 `isGroupByKey: true`，且 type 为 `FieldType.Text`
- **必须**有一项 `primary: true`，type 为 `Text` 或 `Number`，且不可 `hidden`
- `execute.data` 的 key 对应 `properties[].key`
- 缺主属性或分组键时，Object 字段**不会更新**

```typescript
data: {
  id: `${Date.now()}`,       // 可作 groupByKey
  name: "主属性值",           // primary
  amount: 123.45,
}
```

## execute 签名

```typescript
execute: async (
  formItemParams: Record<string, unknown>,
  context: ExecuteContext
) => ExecuteResult
```

### context 常用字段

| 字段 | 说明 |
|------|------|
| `fetch(url, options?, authorizationId?)` | 外网请求；第三参为 `authorizations[].id` |
| `baseSignature` | 流量验签数据（本地调试为固定值） |
| `packID` | 捷径上线后唯一 ID |
| `baseID` / `tableID` | 多维表格/表 ID（baseID 无法定位具体 base） |
| `tenantKey` | 租户 ID |
| `timeZone` | 如 `Asia/Shanghai` |
| `logID` | 排错用 |
| `hasQuota` | 付费权益 |

## 返回值

```typescript
{
  code: FieldCode.Success,  // 用 code 向用户报错，不要依赖 msg
  data: /* 与 resultType 一致 */,
  msg?: string,             // 仅内部日志，不展示给用户
}
```

### FieldCode

| 值 | 含义 |
|----|------|
| `Success` | 成功 |
| `ConfigError` | 用户配置不合法 |
| `AuthorizationError` | 授权错误 |
| `PayError` | 付费异常 |
| `RateLimit` | 限流 |
| `QuotaExhausted` | quota 耗尽 |
| `InvalidArgument` | 参数错误（配置合法但代码未兼容） |
| `Error` | 通用失败（优先用上面更具体的 code） |

## context.fetch 与域名白名单

```typescript
basekit.addDomainList(["example.com", "feishu.cn"]);
// 可访问子域；支持 localhost、IP；不要写 https:// 或路径或端口
```

未声明的域名请求会被拒绝。`addDomainList` **只能调用一次**。

```typescript
const res = await context.fetch("https://api.example.com/v1", {
  method: "POST",
  headers: { "content-type": "application/json" },
  body: JSON.stringify(payload),
}, "auth_id_1"); // 可选：授权 id
```

## 附件 buffer（FaaS 内处理）

FieldSelect 选附件后，用 `tmp_url` + `context.fetch` 取 buffer（须把附件域名加入 `addDomainList`）：

```typescript
const attachment = formItemParams.attachments?.[0];
if (attachment?.tmp_url) {
  const response = await context.fetch(attachment.tmp_url);
  const buffer = await response.buffer();
  // 处理 buffer...
}
```

## 常见错误

| 现象 | 排查 |
|------|------|
| `formItemParams.xxx` 为 `undefined` | mockData/formItems key 大小写；是否重建字段 |
| 数据写不入表 | `resultType` 与 `data` 类型不一致 |
| fetch 失败 | 域名白名单、URL 是否公网可达 |
| 改代码后仍异常 | **删除字段捷径后重新创建** |
