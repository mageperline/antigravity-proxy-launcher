# Antigravity Proxy Launcher — 免 TUN 模式独立代理启动器

[English](./README.en.md) | 简体中文

> **不开 VPN 全局 TUN 模式**，让 Windows 版 Antigravity 2.0+ 的 **AI 请求（Go 后端）与界面流量（Chromium）** 全部走本地代理端口（如 Clash `7890`、v2rayN `10809` 等），**不修改任何系统级/用户级环境变量，不影响其他任何软件**。

---

## 💡 为什么需要这个项目？

很多用户在使用 Antigravity 时会发现：即使开了系统代理、甚至给快捷方式加了 `--proxy-server`，**界面能打开，但登录和 AI 对话依然失败**，被迫开启 VPN 的 TUN（虚拟网卡全局劫持）模式。

根本原因在于 **Antigravity 2.0+ 是 Electron + Go 双栈架构**，存在两条完全独立的网络路径：

| 路径 | 承载进程 | 负责内容 | 遵循什么代理配置 |
| :--- | :--- | :--- | :--- |
| **A. Chromium 网络栈** | `Antigravity.exe`（多进程） | 界面渲染、内嵌浏览器、更新检查 | 系统代理 / `--proxy-server` 启动参数 |
| **B. Go 后端** | `resources\bin\language_server.exe` | **全部 AI 请求**、认证、模型调用 | **只认环境变量**，不认 Chromium 参数 |

**只配 `--proxy-server` 只能打通路径 A，路径 B 依然直连失败。**
本启动器通过进程级环境变量注入 + Chromium 启动参数，一次性打通双通道，同时把影响范围严格限制在 Antigravity 进程树内。

---

## 🚀 快速使用

1. **下载本项目**（或直接下载 [`Antigravity-Proxy.bat`](./Antigravity-Proxy.bat) 放到任意固定目录，如 `D:\Tools\antigravity-proxy-launcher\`）。
2. **修改代理端口**：用记事本打开 `Antigravity-Proxy.bat`，将顶部的 `AG_PORT` 改为你本地 VPN / 代理软件的 **HTTP 代理端口**（例如 Clash 默认 `7890`，v2rayN 默认 `10809`）：
   ```bat
   set "AG_PORT=7890"
   ```
   > 如果你的 Antigravity 安装在非默认路径，可同步修改 `AG_APP`。
3. **启动**：双击 `Antigravity-Proxy.bat`（建议右键「发送到 → 桌面快捷方式」替换原有桌面图标）。

---

## 🔍 原理与验证

### 1. 为什么确定 Go 后端支持环境变量？
- 通过解包 `resources\app.asar` 中的 `dist\languageServer.js` 可知，后端由父进程 `spawn` 拉起并完整继承 `process.env`。
- 对 `language_server.exe` 做二进制符号检查，存在 Go 标准库 `net/http.ProxyFromEnvironment` 及 `golang.org/x/net/http/httpproxy` 符号。
- 实测注入 `HTTPS_PROXY` 后，`language_server.exe` 会直接向本地代理发起 `CONNECT oauth2.googleapis.com:443` 等隧道请求。

### 2. 如何验证双通道已生效？
启动 Antigravity 并发起一次对话后，在命令行运行：
```cmd
netstat -ano | findstr :7890
```
（将 `7890` 替换为你的实际端口），查看 `ESTABLISHED` 连接对应的 PID：
```cmd
tasklist /FI "PID eq <PID>"
```
若能同时看到 **`language_server.exe`** 和 **`Antigravity.exe`** 连接到你的代理端口，即说明双通道均已走代理。

---

## ⚠️ 常见踩坑与注意事项

| 坑 | 现象 | 对策 |
| :--- | :--- | :--- |
| **端口在监听 ≠ 能翻墙** | 某些本地软件也监听类似端口，但实际无法访问 Google | 用 `curl -x http://127.0.0.1:<端口> -o NUL -w "%{http_code}" https://www.google.com/generate_204` 验证（返回 `204` 才算通） |
| **只配 Chromium 参数** | 界面正常但 AI 对话报错 | 必须同时注入 `HTTP_PROXY` / `HTTPS_PROXY` |
| **使用 `setx` 写入变量** | 导致电脑上其他软件全部被强制走代理 | 脚本中使用 `set`（仅当前进程树生效），切勿改成 `setx` |
| **本地回环被代理劫持** | 界面与本地后端通信异常 | 脚本已配置 `--proxy-bypass-list=localhost;127.0.0.1;::1` 与 `NO_PROXY` |
| **bat 文件编码问题** | 含中文注释的 UTF-8 bat 在 `cmd` 下执行异常 | 本项目 `.bat` 脚本全程使用纯 ASCII/英文，兼容所有 Windows 区域设置 |

---

## 📄 开源协议

基于 [MIT License](./LICENSE) 开源。
