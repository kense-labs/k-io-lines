# k-io-lines

K0007 · 增量分行 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 LF 增量分行，吞掉紧邻 LF 的 CR，末尾孤立 CR 保留。每行最多 4096 字节，限制含 CR 不含 LF。每次最多追加一行，超限时保留游标和已缓存字节。按字节分隔，不校验编码或处理 Unicode 换行符。

## 使用与验证

在消费项目运行 `k add kense-labs/k-io-lines` 和 `k lock`，然后在源码中使用 `import io_lines;`。

[实现](io_lines.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

缓存和新片长度各 0–3，预算 0–6，交叉 LF 后还有数据、末尾和等待三种状态。对照独立长度公式检查消费、输出与失败保留。端到端枚举 10 字节混合文本的全部 512 种切分，另含空片和扩容重试。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
