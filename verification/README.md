# 有限域契约验证

- 实现提交 `e74137b40f0494b86960950c47ab67ea011a2789`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为生成 HTTP/1.1 最终响应并接管已连接套接字，支持 Content-Length、HEAD、分块传输及禁止正文的状态。拒绝重复头、控制字符和外部指定的分帧头，限制最多 32 个自定义头。预算约束单条报文。每次关闭连接，未支持持久连接、流式输入和 TLS，传输中断可能留下部分报文。
- [独立判据及枚举](model.k) 生成 360 个观察值，期望为真的有 33 个，为假的有 327 个。
- 输入边界为八种状态、五种头名、三种正文长度及三种发送模式，检查允许组合、实际字节、空正文和失败保留。另以真实回环检查分块边界、HEAD 长度、预算拒绝后关闭与非法头值。
- 契约文件 SHA-256 为 `8901e0d491f8c4912c506fec7d31d0a317ed9fe800bdebf1ad1e9b37d0266312`。

## 结果

```text
states: 719 generated, 360 distinct, 0 left on queue, depth 2
actions (times enabled): Done=359 Evaluate=359
VERDICT: PASS
states: 721 generated, 361 distinct, 0 left on queue, depth 2
actions (times enabled): Done=360 Evaluate=360
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `code < 200` 改为 `code < 199` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
