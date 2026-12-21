# 事件式转码接口草案

建议导入名为 `json_event`。以下为讨论用伪签名，未承诺 K ABI。

```text
transcode_events(src, max_depth, out) -> i64
event_kind_name(kind) -> const u8[:]
count_kind(ev, kind) -> i64
is_balanced(ev) -> bool
event_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档节点与选项，首个夹具使用「为事件式转码构造最小有效文档节点与选项，调用 transcode_events。对照组覆盖对象、数组、空值和 Unicode 键」 |
| 成功 | 返回节点或结构化错误，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。嵌套超限时终止并报告路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
