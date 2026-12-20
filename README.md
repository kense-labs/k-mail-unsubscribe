# k-mail-unsubscribe

K0539 · 订阅退出处理 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 8058 一键退订处理：校验 List-Unsubscribe=One-Click 正文、HTTPS 退订地址、签名令牌及幂等退订表。

## 架构与安装

根门面 [`mail_unsubscribe.k`](mail_unsubscribe.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import mail_unsubscribe;`：

```sh
k add kense-labs/k-mail-unsubscribe --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](mail_unsubscribe.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：One-Click 正文匹配、HTTPS/HTTP 协议、签名匹配及重复退订幂等性组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
