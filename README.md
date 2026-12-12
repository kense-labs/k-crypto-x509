# k-crypto-x509

K 语言的证书解析信任库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

保留固定 Ed25519 根公钥直签的单 DNS SAN 校验。P-256/SHA-256 路径支持 DER 根直接签发或经过一层中间证书，核对有效期、签发者名称、签名、CA 路径长度、密钥用途、服务端用途及多项 SAN 中的精确小写 DNS 或 IPv4 匹配。未覆盖完整 PKIX、撤销、通配符、IPv6 匹配和其他算法组合，限实验环境。

## 使用

```k
import crypto_x509 from "kense-labs/k-crypto-x509@main";
```

[实际接口](crypto_x509.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为保留原 72 项 Ed25519 判据，增加 10 组 P-256 路径或输出条件、5 个名称和 3 个时间点的 150 项组合，共 222 项。独立 OpenSSL 证书覆盖直签、中间证书、用途错误、路径长度限制、缺少中间证书、两级签名篡改、尾随数据及短输出。失败检查输出未变化。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
