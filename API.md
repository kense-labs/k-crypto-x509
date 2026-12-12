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
