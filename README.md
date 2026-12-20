# k-messaging-jetstream

K0566 · 持久消息流 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

NATS JetStream 持久拉取消费者批控：约束 max_ack_pending 未确认限额、流序列边界与截止时间检查。

## 架构与安装

根门面 [`messaging_jetstream.k`](messaging_jetstream.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import messaging_jetstream;`：

```sh
k add kense-labs/k-messaging-jetstream --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](messaging_jetstream.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：待确认数、未确认上限、流剩余条数、请求批量大小与超时状态组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
