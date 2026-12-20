# k-crypto-hkdf

K0326 · 密钥派生 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc5869 实现 HKDF-SHA256 的提取、扩展、可选预期值核对与句柄释放。原始扩展接受 0–8160 字节，核对入口要求非空预期，失败不交付结果。使用纯 K HMAC 后端，未接入外部审计后端，未证明恒定时序及物理擦除。

## 架构与安装

根门面 [`crypto_hkdf.k`](crypto_hkdf.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import crypto_hkdf;`：

```sh
k add kense-labs/k-crypto-hkdf --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](crypto_hkdf.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：两种 salt、两种 info、八个跨块长度与五种正常及异常模式，核对 Python hmac 固定值、末字节变化、释放后调用和非法长度。另测 RFC 5869 A.1 的 PRK 与 OKM、255 块上界和释放后状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
