# k-web-response

K0444 · 响应构造 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

生成 HTTP/1.1 最终响应并接管已连接套接字，支持 Content-Length、HEAD、分块传输及禁止正文的状态。拒绝重复头、控制字符和外部指定的分帧头，限制最多 32 个自定义头。预算约束单条报文。每次关闭连接，未支持持久连接、流式输入和 TLS，传输中断可能留下部分报文。

## 使用与验证

在消费项目运行 `k add kense-labs/k-web-response` 和 `k lock`，然后在源码中使用 `import web_response;`。

[实现](web_response.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

八种状态、五种头名、三种正文长度及三种发送模式，检查允许组合、实际字节、空正文和失败保留。另以真实回环检查分块边界、HEAD 长度、预算拒绝后关闭与非法头值。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
