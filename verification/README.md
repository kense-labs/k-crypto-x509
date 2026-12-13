# 有限域契约验证

- 实现提交 `7d90165ec7ec27de2329f911b92c818de6427dbd`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为保留固定 Ed25519 根公钥直签的单 DNS SAN 校验与 P-256/SHA-256 路径校验，并新增面向 dynamiclistener 的 SAN 校验、RFC 6125 单标签通配符覆盖、listener.cattle.io/cn-* 注解键哈希截断、MaxSANs 门限、证书到期窗口判定、SHA-1 指纹、PEM 编码及纯 K P-256 X.509 v3 服务端证书签发。未覆盖完整 PKIX、撤销、ACME 或恒定时间实现，限实验环境。
- [独立判据及枚举](model.k) 生成 342 个观察值，期望为真的有 65 个，为假的有 277 个。
- 输入边界为保留原 222 项 Ed25519 与 P-256 校验判据，新增 120 项动态证书管理判据（SAN/通配符/注解键 24 项、needs_update 与 MaxSANs 24 项、到期窗口 24 项、SHA-1 指纹与 PEM 16 项、纯 K P-256 服务端证书签发及 validate_p256 交叉复核 32 项），共 342 项。失败路径检查输出未变化。
- 契约文件 SHA-256 为 `b908f41c77c8605b4fabbe5d7da253c8aece59dcbc1eaa3862055010f2eedc06`。

## 结果

```text
states: 683 generated, 342 distinct, 0 left on queue, depth 2
actions (times enabled): Done=341 Evaluate=341
VERDICT: PASS
states: 685 generated, 343 distinct, 0 left on queue, depth 2
actions (times enabled): Done=342 Evaluate=342
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if max_sans > 0 && count >= max_sans { return false; }` 改为 `        if false { return false; }` 后，第 250 号观察值出现反例。预期 0，实际 1，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
