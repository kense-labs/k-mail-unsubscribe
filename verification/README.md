# 有限域契约验证

- 实现提交 `251203188ecbeb5cfe3f5060a7f284676899b7ca`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 8058 一键退订处理：校验 List-Unsubscribe=One-Click 正文、HTTPS 退订地址、签名令牌及幂等退订表。
- [独立判据及枚举](model.k) 生成 8 个观察值，期望为真的有 1 个，为假的有 7 个。
- 输入边界为One-Click 正文匹配、HTTPS/HTTP 协议、签名匹配及重复退订幂等性组合。
- 契约文件 SHA-256 为 `7e3a9be0a123353d7e94aed656e60a026510cb810bae2e9efff06b9dfc520618`。

## 结果

```text
states: 15 generated, 8 distinct, 0 left on queue, depth 2
actions (times enabled): Done=7 Evaluate=7
VERDICT: PASS
states: 17 generated, 9 distinct, 0 left on queue, depth 2
actions (times enabled): Done=8 Evaluate=8
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `body != "List-Unsubscribe=One-Click"` 改为 `body == "List-Unsubscribe=One-Click"` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
