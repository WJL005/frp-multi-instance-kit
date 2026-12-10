# FRP multi-instance kit

在同一台服务器上部署多套**完全独立**的 FRP：独立 bind 端口、独立 token、独立 dashboard、独立代理端口段。

## 最重要的坑

`frps.toml` 里同时出现以下配置，会导致 frpc 报 `EOF` / `session shutdown` / `connection reset by peer`：

```toml
transport.tls.force = true
transport.tls.certFile = ...
transport.tls.keyFile = ...
transport.tls.trustedCaFile = ...
```

而交付给客户端的 frpc 只有 `tls.enable = true`，**不信任这张自签 CA**。三者叠加必然握手失败。

**正确做法：删掉上述四行，改纯 token；frpc 同步删掉 `tls.enable`。**

对照实验：临时起一个纯 token 的 frps，frpc 立刻 `login success` —— 证明 FRP 本身没问题，唯一故障点是服务端 TLS 配置。

## 端口规划

| 实例 | bind | 代理端口 | dashboard |
|---|---|---|---|
| A | 920 | 921–925 | 955（仅 127.0.0.1） |
| B | 930 | 931–935 | 956（仅 127.0.0.1） |

数据端口放行公网；dashboard 绑回环口，走 SSH 隧道访问。

## 使用

```bash
# 1. 准备 .env（占位符，不要提交）
cp examples/.env.example .env
# 编辑 A_TOKEN / B_TOKEN / 面板账号

# 2. 起服务
cp docker-compose.example.yml docker-compose.yml
docker compose up -d

# 3. 改 frpc 示例，连接 A 或 B
cp frpc.example.toml frpc.toml

# 4. 交付前做端到端验证（不是只看容器 Up）
scripts/verify_frp.sh A
```

## 验收标准（四项缺一不可）

1. frpc 日志出现 `login success` + `start proxy success`
2. dashboard `/api/proxy/tcp` 能看到注册的代理
3. 访问代理端口有预期响应（BasicAuth 返回 401 属正常）
4. dashboard 页面本身公网不可达，SSH 隧道可达

## 文件

- `docker-compose.example.yml` — 双实例编排
- `frps.example.toml` — 服务端纯 token 模板
- `frpc.example.toml` — 客户端模板
- `scripts/verify_frp.sh` — 端到端验证脚本
- `examples/.env.example` — 凭据占位符

## License

MIT
