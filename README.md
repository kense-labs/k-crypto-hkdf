# k-crypto-hkdf

K0326 · 密钥派生 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc5869 实现 HKDF-SHA256 的提取、扩展、可选预期值核对与句柄释放。原始扩展接受 0–8160 字节，核对入口要求非空预期，失败不交付结果。使用纯 K HMAC 后端，未接入外部审计后端，未证明恒定时序及物理擦除。

## 使用与验证

在消费项目运行 `k add kense-labs/k-crypto-hkdf` 和 `k lock`，然后在源码中使用 `import crypto_hkdf;`。

[实现](crypto_hkdf.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两种 salt、两种 info、八个跨块长度与五种正常及异常模式，核对 Python hmac 固定值、末字节变化、释放后调用和非法长度。另测 RFC 5869 A.1 的 PRK 与 OKM、255 块上界和释放后状态。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
