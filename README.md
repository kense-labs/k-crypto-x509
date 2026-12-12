# k-crypto-x509

K 语言的证书解析信任库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

固定 Ed25519 根公钥直接签发的 DER v3 叶证书，校验签名、UTC 时间与唯一小写 DNS SAN。仅允许单个 SAN 扩展，时间参数格式 YYYYMMDDhhmmss。不支持中间证书、撤销或完整 PKIX。

## 使用

```k
import crypto_x509 from "kense-labs/k-crypto-x509@main";
```

[实际接口](crypto_x509.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为本地 CA 签发 localhost，覆盖时间边界、域名错误、签名逐字节篡改与输出保留。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
