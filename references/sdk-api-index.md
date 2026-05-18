# Base JS SDK 索引

> 完整文档：https://lark-base-team.github.io/js-sdk-docs/zh/api/guide  
> 入口：`import { bitable } from '@lark-base-open/js-sdk'`

## 模块树

```text
bitable
├── base      # 多维表格实例、表管理、选区、权限
├── ui        # Toast、切表/视图、记录详情、选记录对话框
└── bridge    # 存储、主题、用户/租户、跳转其他插件
     └── table → field / record / view / cell
```

## Base（`bitable.base`）

| API | 用途 |
|-----|------|
| `getActiveTable()` | 当前选中的表 |
| `getTable(id \| name)` | 按 id/名取表 |
| `getTableList()` / `getTableMetaList()` | 枚举表 |
| `getSelection()` | baseId/tableId/viewId/fieldId/recordId |
| `isEditable()` | 是否可编辑 |
| `getPermission(params)` | 细粒度权限（高级权限用 Field/Record） |
| `addTable({ name })` | 建表 |
| `batchUploadFile(files)` | 上传得 fileToken |
| `onSelectionChange(cb)` | 选区变化 |

[Base 模块](https://lark-base-team.github.io/js-sdk-docs/zh/api/base)

## Table

| API | 用途 |
|-----|------|
| `getField<T>(id \| name)` | 强类型字段（推荐） |
| `getFieldMetaListByType<T>(FieldType)` | 按类型筛字段元数据 |
| `getRecords({ pageSize, pageToken, viewId })` | 分页读行（≤5000/次） |
| `getCellValue(fieldId, recordId)` | 读单元格 |
| `setCellValue` / `setRecord` / `setRecords` | 写单元格/行 |
| `addRecord` / `addRecords` | 新增行 |
| `getCellAttachmentUrls` | 附件 URL |
| `getViewById` / `getViewList` | 视图 |

[Table 模块](https://lark-base-team.github.io/js-sdk-docs/zh/api/table)

## Field

从 Table 获取，传入泛型获得类型提示：

```typescript
const f = await table.getField<IAttachmentField>(fieldId);
const cell = await f.createCell(file);
await table.addRecord(cell);
```

各字段类型文档：https://lark-base-team.github.io/js-sdk-docs/zh/api/field

## Record / Cell

- **Record**：行；`getCellByField(fieldId)` — 大量遍历时有性能开销
- **Cell**：`getValue()` / `setValue()` — 优先经 Field 创建/获取

[Record](https://lark-base-team.github.io/js-sdk-docs/zh/api/record) | [Cell](https://lark-base-team.github.io/js-sdk-docs/zh/api/cell)

## View

视图管展示顺序、筛选、分组。`View` 内字段/记录列表**有序**。

| 类型 | 文档 |
|------|------|
| GridView | https://lark-base-team.github.io/js-sdk-docs/zh/api/view/grid |
| KanbanView | .../view/kanban |
| FormView | .../view/form |
| GalleryView | .../view/gallery |
| GanttView | .../view/gantt |
| CalendarView | .../view/calendar |

GridView 常用：`getVisibleRecordIdList()`、`getFilterInfo()` / `addFilterCondition`、`applySetting()` 持久化筛选。

## UI（`bitable.ui`）

| API | 用途 |
|-----|------|
| `showToast({ toastType, message })` | 全局提示 |
| `switchToTable(tableId)` | 切表 |
| `switchToView(tableId, viewId)` | 切视图 |
| `selectRecordIdList(tableId, viewId)` | 弹窗选记录 |
| `showRecordDetailDialog({ tableId, recordId })` | 记录详情 |
| `getSelectOptionColorInfoList()` | 单选/多选 55 色 |

[UI 模块](https://lark-base-team.github.io/js-sdk-docs/zh/api/ui)

## Bridge（`bitable.bridge`）

| API | 用途 |
|-----|------|
| `setData` / `getData` / `onDataChange` | 插件私有存储 |
| `getTheme` / `onThemeChange` | 主题 |
| `getLocale` / `getLanguage` | 语言 |
| `getBaseUserId()` | 用户 ID（推荐） |
| `getTenantKey()` | 租户 |
| `getBitableUrl({...})` | 生成多维表格链接 |
| `navigateToExtension(extensionId)` | 跳转其他插件 |

[Bridge 模块](https://lark-base-team.github.io/js-sdk-docs/zh/api/bridge)

## 错误码

随 SDK 版本更新：https://lark-base-team.github.io/js-sdk-docs/zh/api/common/error-code

## 字段捷径 vs 边栏 SDK

| | 字段捷径 FaaS | 边栏插件 |
|--|--------------|----------|
| 包 | `@lark-opdev/block-basekit-server-api` | `@lark-base-open/js-sdk` |
| 运行环境 | 飞书 Node 14 沙箱 | 用户浏览器 iframe |
| 数据写回 | `execute` 返回 `data` | `table.setCellValue` 等 |

两者不要混用包名。
