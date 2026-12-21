# k-crypto-x509

English | [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![Version](https://img.shields.io/badge/version-v0.2.2-1d4ed8.svg)](CHANGELOG.md) [![E2E Coverage](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![TLC Verified](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0322** · Pure-K **证书解析信任** library (`数据格式与安全 / 密码服务`) for the [Kense K Language Ecosystem](https://github.com/kense-labs/kense/tree/main/ecosystem).

## Overview

保留固定 Ed25519 根公钥直签的单 DNS SAN 校验与 P-256/SHA-256 路径校验，并新增面向 dynamiclistener 的 SAN 校验、RFC 6125 单标签通配符覆盖、listener.cattle.io/cn-* 注解键哈希截断、MaxSANs 门限、证书到期窗口判定、SHA-1 指纹、PEM 编码及纯 K P-256 X.509 v3 服务端证书签发。未覆盖完整 PKIX、撤销、ACME 或恒定时间实现，限实验环境。

## Architecture

- **Public Facade**: [`crypto_x509.k`](crypto_x509.k) (`namespace crypto_x509;`) exposes stable domain types, diagnostics, and primary APIs.
- **Isolated Internals**: [`internal/`](internal/) (`crypto_ecdsa.k, digest_sha2.k, modular.k`) encapsulates core algorithms and invariants in package-scoped namespaces for collision-free multi-package imports.
- **Zero Native/FFI Dependencies**: 100% pure K (`>=0.8.5`), offline-lockable via `k.kcl` + `k.lock`.

## Installation & Usage

Install via the K package manager (`k >= 0.8.5`) with SemVer range resolution:

```sh
k add kense-labs/k-crypto-x509 --version "^0.2.2"
k lock
k audit
```

Import the root module in your K source file:

```k
import crypto_x509;
```

See [`tests/e2e.k`](tests/e2e.k) for complete runnable end-to-end examples covering normal flows, error diagnostics, and isolated replay.

## Verification & Quality Gates

| Gate | Status | Evidence |
| --- | --- | --- |
| Pure-K Purity | **PASS** (zero FFI / foreign code) | [`crypto_x509.k`](crypto_x509.k) |
| End-to-End Tests | **PASS** (**100.00%** `.k` line coverage via `clang --coverage` + `llvm-cov`) | [`tests/e2e.k`](tests/e2e.k) |
| Formal Verification | **PASS x2** (342 bounded observations, TLC 1.7.4 `Prefix` & `Full`, `able-to-fail`, `escape-hatches: 0`) | [`verification/README.md`](verification/README.md) |
| Mutation Testing | **KILLED** (single-site source mutant caught with recorded counterexample) | [`verification/contract.json`](verification/contract.json) |
| Package & SemVer | **PASS** (`k lock`, `k audit`, `k build -O3 --lto --cpu=native`, `k publish --dry-run`, consumer install verified) | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| Performance | **PASS** (`-O3 --lto --cpu=native`, BCE-optimized pure K) | [`k.kcl`](k.kcl) |


Run all checks locally:

```sh
k task ci
```

Verification domain: 保留原 222 项 Ed25519 与 P-256 校验判据，新增 120 项动态证书管理判据（SAN/通配符/注解键 24 项、needs_update 与 MaxSANs 24 项、到期窗口 24 项、SHA-1 指纹与 PEM 16 项、纯 K P-256 服务端证书签发及 validate_p256 交叉复核 32 项），共 342 项。失败路径检查输出未变化。

## Versioning & Documentation

This package follows [SemVer 2.0.0](https://semver.org/) and the [K Ecosystem Versioning Policy](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md).

- [CHANGELOG](CHANGELOG.md) · [Architecture & Design](DESIGN.md) · [API Specification](API.md) · [Acceptance Criteria](ACCEPTANCE.md)

## License

Licensed under the [MIT License](LICENSE).
