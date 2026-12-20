# k-json-event

K0237 · 事件式转码 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

流式 JSON 事件令牌化与转码，输出 OBJ/ARR 起止与标量事件序列，使用栈校验定界符配对与最大嵌套深度。

## 架构与安装

根门面 [`json_event.k`](json_event.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import json_event;`：

```sh
k add kense-labs/k-json-event --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](json_event.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖数组与对象嵌套、深度限制、错配定界符与未闭合字符串共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
