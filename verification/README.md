# 有限域契约验证

- 实现提交 `e9dc4bae4027fc29903d650140a502e1fad3951b`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为保留固定 Ed25519 根公钥直签的单 DNS SAN 校验。P-256/SHA-256 路径支持 DER 根直接签发或经过一层中间证书，核对有效期、签发者名称、签名、CA 路径长度、密钥用途、服务端用途及多项 SAN 中的精确小写 DNS 或 IPv4 匹配。未覆盖完整 PKIX、撤销、通配符、IPv6 匹配和其他算法组合，限实验环境。
- [独立判据及枚举](model.k) 生成 222 个观察值，期望为真的有 8 个，为假的有 214 个。
- 输入边界为保留原 72 项 Ed25519 判据，增加 10 组 P-256 路径或输出条件、5 个名称和 3 个时间点的 150 项组合，共 222 项。独立 OpenSSL 证书覆盖直签、中间证书、用途错误、路径长度限制、缺少中间证书、两级签名篡改、尾随数据及短输出。失败检查输出未变化。
- 契约文件 SHA-256 为 `2fd015d97ff4a5ffa888954e8bf3346bc2e070e0bfa8cc8f43bc65ea0ff5a286`。

## 结果

```text
states: 443 generated, 222 distinct, 0 left on queue, depth 2
actions (times enabled): Done=221 Evaluate=221
VERDICT: PASS
states: 445 generated, 223 distinct, 0 left on queue, depth 2
actions (times enabled): Done=222 Evaluate=222
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    return matched && usage && server;` 改为 `    return matched && usage;` 后，第 102 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
