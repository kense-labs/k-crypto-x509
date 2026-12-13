# 证书解析信任接口草案

建议导入名为 `crypto_x509`。以下为讨论用伪签名，未承诺 K ABI。

```text
validate_chain(input, options) -> Result
x509_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 后端句柄与请求，首个夹具使用「为证书解析信任构造最小有效后端句柄与请求，调用 validate_chain。对照组覆盖有效测试向量与替换单字节的样例」 |
| 成功 | 返回校验状态或资源句柄，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。未通过验证时不交付受保护结果 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## P-256 服务端证书路径

`validate_p256(leaf, intermediate, anchor, host, now, out)` 接受单张 DER 叶证书、可为空的中间 DER、调用方信任的 DER 根证书、小写 DNS 名或规范 IPv4 字符串、UTC 整数 YYYYMMDDhhmmss 和 65 字节可写切片。成功写入未压缩 SEC1 公钥。失败返回 false 并保留输出。

每张证书最多 16384 字节。仅接受 P-256 公钥和带 SHA-256 的 ECDSA 签名。签发者与主体按 DER 内容精确比较。信任锚来自调用方，无须验证其自签名。CA 必须有关键 Basic Constraints 及签发用途。叶必须有数字签名和 serverAuth 用途。SKI、AKI 仅视为非关键提示，其他不支持的扩展拒绝。参考 [RFC 5280](https://www.rfc-editor.org/rfc/rfc5280#section-6)。未实现任意路径发现、名称约束、策略树或撤销查询。测试只保留公有证书与公开验证点。

## 动态服务端证书与 SAN 管理（dynamiclistener）

面向 K3s `github.com/rancher/dynamiclistener` 的纯 K 动态证书路径：

- `san_valid(cn)`、`san_is_wildcard(cn)`、`san_covered_by_wildcard(cn, existing_nl)`：校验 DNS、单标签最左通配符（RFC 6125 `*.example.com` 仅覆盖 `foo.example.com`，不覆盖 `a.b.example.com`、`example.com` 或另一通配符）、IPv4 与 IPv6 名称。
- `cn_annotation_key(cn, out)`：按 `dynamiclistener/factory/gen.go` 规则生成 `listener.cattle.io/cn-...` 注解键；当完整键长度达到 64 或含 `:`、`*` 时替换为 `_`、截断至 56 字节并附加 `-` 与 6 位小写 SHA-256 十六进制前缀。
- `needs_update(existing_nl, requested_nl, max_sans)`：判断请求 SAN 是否有未覆盖项；若 `max_sans > 0` 且已有有效 SAN 数量已达上限则返回 `false`。
- `cert_not_after(der)`、`cert_is_expiring(der, now, warn_days)`：解析 DER 证书 `notAfter`（UTC `YYYYMMDDhhmmss`）并按公历天数判断是否进入续期告警窗口（含恰好等于窗口或已过期）。
- `cert_fingerprint_sha1(der, out)`、`pem_encode(label, der, out)`：输出 `SHA1=<40位大写十六进制>` 指纹与 64 列 PEM 文本。
- `generate_p256_key(sec1_out)`、`issue_server_cert(ca_der, ca_key_sec1, leaf_key_sec1, cn, org, sans_nl, serial, not_before, not_after, out_der)`：校验 P-256 CA 证书及对应私钥，按 RFC 5280 构造含 `BasicConstraints(CA:FALSE)`、`KeyUsage`、`EKU(serverAuth)` 与 DNS/IPv4/IPv6 SAN 的 v3 TBS，并以纯 K RFC 6979 ECDSA-P256-SHA256 签发 DER 服务端证书；失败保留 `out_der`。未实现完整 PKIX 策略、ACME/HTTP-01 或恒定时间算术，限实验环境。
