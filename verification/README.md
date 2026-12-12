# 有限域契约验证

- 实现提交 `839222e4d51efd49b416f3bf2d8e9f3a87f6d2e9`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://www.rfc-editor.org/rfc/rfc5869 实现 HKDF-SHA256 的提取、扩展、可选预期值核对与句柄释放。原始扩展接受 0–8160 字节，核对入口要求非空预期，失败不交付结果。使用纯 K HMAC 后端，未接入外部审计后端，未证明恒定时序及物理擦除。
- [独立判据及枚举](model.k) 生成 160 个观察值，期望为真的有 32 个，为假的有 128 个。
- 输入边界为两种 salt、两种 info、八个跨块长度与五种正常及异常模式，核对 Python hmac 固定值、末字节变化、释放后调用和非法长度。另测 RFC 5869 A.1 的 PRK 与 OKM、255 块上界和释放后状态。
- 契约文件 SHA-256 为 `0e69d0658bf3050b923f76ab73ab20516563e4d2a6ec084f6a4259693941ae7f`。

## 结果

```text
states: 319 generated, 160 distinct, 0 left on queue, depth 2
actions (times enabled): Done=159 Evaluate=159
VERDICT: PASS
states: 321 generated, 161 distinct, 0 left on queue, depth 2
actions (times enabled): Done=160 Evaluate=160
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if diff == 0 { out.append(buf); }` 改为 `if diff != 0 { out.append(buf); }` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
