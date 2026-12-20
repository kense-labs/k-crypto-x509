# Changelog

All notable changes to `k-crypto-x509` follow [SemVer 2.0.0](https://semver.org/) and the K ecosystem versioning policy.

## [0.2.1] - 2026-12-20

### Changed
- Achieved **100.00% E2E `.k` source-line coverage** (1002/1002 executable lines via `clang --coverage` + `llvm-cov`).
- Added complete bilingual documentation (`README.md` in English + `README.zh-CN.md` in Simplified Chinese) under the MIT License.
- Re-verified `k task ci`, dual-bound TLC 1.7.4 formal proofs, source mutation counterexample, and consumer SemVer installation on K `>=0.8.5`.

## [0.2.0] - 2026-12-20

### Changed
- Upgraded package toolchain baseline to pure K `>=0.8.5` (`edition = "2026"`).
- Added declarative `tasks` (`fmt`, `check`, `test`, `verify`, `build`, `ci`) in `k.kcl`.
- Re-verified E2E tests, finite-domain oracle, dual-bound TLC 1.7.4 proofs, source mutation counterexample, and consumer `k add` installation.
- Tagged historical `v0.1.0` (`f923836f2b1e`) and release `v0.2.0` for SemVer version evolution.

## [0.1.0] - 2026-12-12

### Added
- Initial verified pure-K implementation (`f923836f2b1e`) with E2E test and bounded TLC contract verification.
