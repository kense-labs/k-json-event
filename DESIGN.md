# 事件式转码设计

## 责任范围

在结构化数据场景中处理文档节点与选项，仅负责事件式转码，向调用方交付节点或结构化错误。同领域的其他功能保持独立，见[职责分工](https://github.com/kense-labs/kense/tree/main/ecosystem/tracks/json.md)。

## 技术路径

- 建议采用标准模块扩展。先核对 json 已提供的能力，记录可以直接复用的接口和缺口。
- 依赖评审建议为「[k-text-utf8](https://github.com/kense-labs/k-text-utf8)」。这些引用只用于设计评审，不代表运行时依赖。
- 调用 `transcode_events` 时的约束为「嵌套超限时终止并报告路径」。资源的归属、失败后的状态和释放时机须写入实现说明。

## 首版完成条件

提交最小调用示例，独立运行[验收用例](ACCEPTANCE.md)，记录 K 编译器版本、平台和失败输出。完成后在主仓库更新成熟度。
