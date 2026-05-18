# 字段捷径高级功能

## 授权（authorizations）

凭证可选。平台已接入的 `platform` 才能直接在 `authorizations` 中使用；未接入需向平台申请。

常用已支持 platform（节选）：`baidu`、`feishu_user`（OAuth2）、`nolibox`、`zhipuAI`、`volcengine` 等——以平台文档为准。

`context.fetch` 第三参数传入 `authorizations[].id` 以携带凭证。

### 五种 APIKey 模式

| 类型 | 行为 | config.json mock（id 一致） |
|------|------|----------------------------|
| `HeaderBearerToken` | `Authorization: Bearer {apiKey}` | `{ "id": "auth_id_1", "apiKey": "..." }` |
| `Basic` | `Authorization: Basic base64(user:pass)` | `{ "id": "...", "username": "...", "password": "..." }` |
| `MultiHeaderToken` | 多个 header，按 params 顺序 | `{ "id": "...", "key1": "...", "key2": "..." }` |
| `MultiQueryParamToken` | query 参数 | 同 MultiHeader 结构 |
| `Custom` | 替换 URL/body 中的 `{{key}}`（勿 URL 编码花括号） | 同 MultiHeader 结构 |

开发阶段**不显示授权 UI**，仅通过 `config.json` 的 `authorizations` 模拟。非必填授权可设空字符串。

### 授权项结构示例

```typescript
{
  id: "auth_id_1",
  platform: "baidu",
  type: AuthorizationType.HeaderBearerToken,
  required: false,
  label: "API Key",
  instructionsUrl: "https://...",
  icon: { light: "...", dark: "..." },
}
```

## 字段选项

```typescript
basekit.addField({
  options: {
    disableAutoUpdate: true, // 关闭自动更新，配置面板不展示自动更新按钮
  },
  // ...
});
```

## 同步 vs 异步执行（发布时选择）

| 模式 | 沙箱等待超时 | 限流维度 |
|------|-------------|----------|
| 同步 | 58s | QPS |
| 异步 | 15min | 并发数 |

## 限流配置（平台侧）

```json
{
  "concurrencyLimit": 100,
  "concurrencyTenantLimit": 10,
  "concurrencyTenantLimitMap": { "1": 1000 }
}
```

`concurrencyLimit` 与 `concurrencyTenantLimit` 须**同时**满足；`concurrencyTenantLimitMap` 命中租户时不受前两者限制。

## 流量验签（baseSignature + packID）

服务端验证请求来自指定捷径：

1. `execute` 请求体携带 `context.baseSignature`、`context.packID`
2. 用平台公钥验签 `baseSignature`，校验 payload 中 `packID` 一致

本地调试时 `baseSignature` 为**固定值**（所有开发者相同）。

验签公钥与 Node 示例见飞书官方「捷径流量标识」文档。

## 国际化（i18n）

```typescript
const { t } = field;

basekit.addField({
  i18n: {
    messages: {
      "zh-CN": { scene: "场景" },
      "en-US": { scene: "Scene" },
      "ja-JP": { scene: "シーン" },
    },
  },
  formItems: [{ label: t("scene"), /* ... */ }],
});
```

未匹配语言时回退英文。

## 格式变更：必须重建字段

以下任一变更都需**删除**表格中已有字段捷径后**重新创建**：

- `formItems` 的 `key`、组件类型、数量变化
- `resultType` 类型或 Object 的 `properties` 结构变化

否则：`formItemParams` 为 `undefined`、写回失败、类型错乱。

## 排错 checklist

1. `config.json` mockData key 与 formItems key **完全一致**（大小写）
2. mockData 值类型与组件一致
3. `label` 使用 `t('key')` 而非硬编码
4. `resultType` ↔ `data` 类型一致
5. 改 schema 后是否已重建字段
6. `addDomainList` 是否包含 fetch 目标域名
7. 附件返回：公网 URL、≤10M、≤5 个
8. 用 `context.logID` 对照平台日志

## 最佳实践摘要

- 入口日志记录 `formItemParams` + `context`（带版本号如 `v1`）
- 用户可见错误用**明确** `FieldCode`，少用泛化 `Error`
- `msg` 仅内部 debug，前缀如 `===捷径代码主动返回错误:`
- 复杂逻辑可放自建服务器，捷径内只调 API
