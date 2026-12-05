# Antigravity Proxy Launcher (No TUN Required)

[English](./README.en.md) | [简体中文](./README.md)

> Run **Antigravity 2.0+** on Windows through your local VPN/proxy port (e.g., Clash `7890`, v2rayN `10809`) **without enabling global TUN mode**—covering both the **Chromium UI** and the **Go AI backend**, without modifying any global environment variables.

---

## 💡 Why Is This Needed?

Many Windows users notice that even with system proxy enabled or `--proxy-server` passed to `Antigravity.exe`, **the UI loads but login and AI chat still fail**, forcing them to turn on global TUN mode.

This happens because **Antigravity 2.0+ uses an Electron + Go dual-stack architecture** with two independent network paths:

| Path | Process | Responsibility | Proxy Mechanism |
| :--- | :--- | :--- | :--- |
| **A. Chromium Stack** | `Antigravity.exe` | UI rendering, embedded browser, updates | System proxy / `--proxy-server` flag |
| **B. Go Backend** | `resources\bin\language_server.exe` | **All AI requests**, auth, model calls | **Environment variables only** (`ProxyFromEnvironment`) |

Passing `--proxy-server` alone only fixes Path A; Path B still bypasses it. This launcher injects process-scoped proxy environment variables for Path B and passes `--proxy-server` for Path A, keeping all other apps untouched.

---

## 🚀 Quick Start

1. Clone this repository or download [`Antigravity-Proxy.bat`](./Antigravity-Proxy.bat).
2. Open `Antigravity-Proxy.bat` in a text editor and set `AG_PORT` to your local VPN/proxy HTTP port (e.g., `7890` for Clash, `10809` for v2rayN):
   ```bat
   set "AG_PORT=7890"
   ```
   *(Update `AG_APP` as well if Antigravity is installed in a custom directory.)*
3. Double-click `Antigravity-Proxy.bat` (or create a Desktop shortcut to it) to launch Antigravity.

---

## 🔍 Verification

After launching Antigravity and sending a chat message, run:
```cmd
netstat -ano | findstr :7890
```
Check the PIDs of `ESTABLISHED` connections with:
```cmd
tasklist /FI "PID eq <PID>"
```
You should see both **`language_server.exe`** and **`Antigravity.exe`** connected to your local proxy port.

---

## 📄 License

Open-sourced under the [MIT License](./LICENSE).
