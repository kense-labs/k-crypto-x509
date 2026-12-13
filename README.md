# k-crypto-x509

K 语言的证书解析信任库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

保留固定 Ed25519 根公钥直签的单 DNS SAN 校验与 P-256/SHA-256 路径校验，并新增面向 dynamiclistener 的 SAN 校验、RFC 6125 单标签通配符覆盖、`listener.cattle.io/cn-*` 注解键哈希截断、`MaxSANs` 门限、证书到期窗口判定、SHA-1 指纹、PEM 编码及纯 K P-256 X.509 v3 服务端证书签发。未覆盖完整 PKIX、撤销、ACME 或恒定时间实现，限实验环境。

## 使用

```k
import crypto_x509 from "kense-labs/k-crypto-x509@main";
```

[实际接口](crypto_x509.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为保留原 222 项 Ed25519 与 P-256 校验判据，新增 120 项动态证书管理判据（SAN/通配符/注解键 24 项、`needs_update` 与 `MaxSANs` 24 项、到期窗口 24 项、SHA-1 指纹与 PEM 16 项、纯 K P-256 服务端证书签发及 `validate_p256` 交叉复核 32 项），共 342 项。失败路径检查输出未变化。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
