# 有限域契约验证

- 实现提交 `06d6b453593af5a7cc684b25eb2241cf20fedc90`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 LF 增量分行，吞掉紧邻 LF 的 CR，末尾孤立 CR 保留。每行最多 4096 字节，限制含 CR 不含 LF。每次最多追加一行，超限时保留游标和已缓存字节。按字节分隔，不校验编码或处理 Unicode 换行符。
- [独立判据及枚举](model.k) 生成 336 个观察值，期望为真的有 192 个，为假的有 144 个。
- 输入边界为缓存和新片长度各 0–3，预算 0–6，交叉 LF 后还有数据、末尾和等待三种状态。对照独立长度公式检查消费、输出与失败保留。端到端枚举 10 字节混合文本的全部 512 种切分，另含空片和扩容重试。
- 契约文件 SHA-256 为 `af78bff726811427042698c87383f68c2b5780ed1259122dc1160c0c09eaa468`。

## 结果

```text
states: 671 generated, 336 distinct, 0 left on queue, depth 2
actions (times enabled): Done=335 Evaluate=335
VERDICT: PASS
states: 673 generated, 337 distinct, 0 left on queue, depth 2
actions (times enabled): Done=336 Evaluate=336
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `r.used + count > limit` 改为 `r.used + count >= limit` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
