# k-crypto-x509

K0322 · 证书解析信任 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

保留固定 Ed25519 根公钥直签的单 DNS SAN 校验与 P-256/SHA-256 路径校验，并新增面向 dynamiclistener 的 SAN 校验、RFC 6125 单标签通配符覆盖、listener.cattle.io/cn-* 注解键哈希截断、MaxSANs 门限、证书到期窗口判定、SHA-1 指纹、PEM 编码及纯 K P-256 X.509 v3 服务端证书签发。未覆盖完整 PKIX、撤销、ACME 或恒定时间实现，限实验环境。

## 架构与安装

根门面 [`crypto_x509.k`](crypto_x509.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import crypto_x509;`：

```sh
k add kense-labs/k-crypto-x509 --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](crypto_x509.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：保留原 222 项 Ed25519 与 P-256 校验判据，新增 120 项动态证书管理判据（SAN/通配符/注解键 24 项、needs_update 与 MaxSANs 24 项、到期窗口 24 项、SHA-1 指纹与 PEM 16 项、纯 K P-256 服务端证书签发及 validate_p256 交叉复核 32 项），共 342 项。失败路径检查输出未变化。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
