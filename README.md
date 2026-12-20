# k-io-lines

K0007 · 增量分行 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 LF 增量分行，吞掉紧邻 LF 的 CR，末尾孤立 CR 保留。每行最多 4096 字节，限制含 CR 不含 LF。每次最多追加一行，超限时保留游标和已缓存字节。按字节分隔，不校验编码或处理 Unicode 换行符。

## 架构与安装

公开接口与实现位于 [`io_lines.k`](io_lines.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import io_lines;`：

```sh
k add kense-labs/k-io-lines --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](io_lines.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：缓存和新片长度各 0–3，预算 0–6，交叉 LF 后还有数据、末尾和等待三种状态。对照独立长度公式检查消费、输出与失败保留。端到端枚举 10 字节混合文本的全部 512 种切分，另含空片和扩容重试。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
