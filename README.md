# VPS Proxy Expert

> 本项目仅供个人学习、网络工程实践和合法用途。请遵守所在地法律法规、VPS 服务商条款和目标网站服务条款。

## 它能做什么

```text
你的电脑 / 手机
  -> FlClash / Mihomo
  -> VLESS Reality 加密隧道
  -> 境外 VPS
  -> 国内访问Google / YouTube / GitHub / Claude / ChatGPT
```

智能体可以接管这些步骤：

- 测试 VPS 机房和线路质量
- 注入 SSH 密钥，减少密码暴露
- 安装 `sing-box`
- 生成 Reality 密钥
- 写入服务端配置
- 启动 systemd 服务
- 放行 `443/tcp` 防火墙
- 开启 BBR 和 fail2ban
- 验收 Reality 伪装和端口连通
- 生成 FlClash / Mihomo YAML
- 指导导入 FlClash
- 做 Google、YouTube、GitHub、Claude、ChatGPT 连通测试
- 做安全收尾：改 root 密码、禁用密码登录

## 不适合什么

本项目不用于：

- 攻击、扫描、撞库、垃圾注册
- 批量账号滥用
- 绕过付费墙或版权限制
- 规避企业、学校、平台的安全策略
- 任何违反法律法规或服务条款的行为

## 项目结构

```text
.
├── README.md
├── AGENTS.md
├── scripts/
│   └── test-vultr-regions.ps1
├── skills/
│   └── vps-proxy-expert/
│       ├── SKILL.md
│       ├── references/
│       └── scripts/
├── docs/
└── reports/
```

核心是：

```text
skills/vps-proxy-expert/
```

把这个目录安装到 Codex 或 Claude Code 的 skills 目录后，智能体就能按流程接管搭建。

## 前置准备

你需要先准备：

| 项目 | 说明 |
|---|---|
| VPS 账号 | 例如 Vultr |
| 付款方式 | 信用卡、PayPal、支付宝等 |
| VPS | Ubuntu 22.04 / 24.04，至少 1GB 内存 |
| 公网 IPv4 | 必须有，避免只用 IPv6 |
| 本地客户端 | FlClash，或其他 Mihomo/Clash Meta 客户端 |
| 智能体工具 | Codex、Claude Code，或其他支持 skill 的 Agent |

首次推荐配置：

| 项目 | 推荐 |
|---|---|
| 类型 | Cloud Compute / Shared CPU |
| 配置 | 1 vCPU / 1GB RAM |
| 系统 | Ubuntu 24.04 LTS x64 |
| 价格 | 约 5 美元/月，按小时计费 |
| 备份 | 首次测试先不开 |
| DDoS | 首次测试先不开 |
| IPv6 | 可开 |
| 公共 IPv4 | 必须保留 |

Vultr 等按小时计费的 VPS 可以创建后测试，不满意就删除。注意：通常必须 `Destroy` 才停止计费，单纯关机/Stop 可能仍会计费。

## 项目启动前的必要输入

买好 VPS 后，从控制台准备这些信息：

```text
IP Address: <VPS_IP>
Username: root
Password: <ROOT_PASSWORD>
OS: Ubuntu 24.04 LTS x64
Region: <REGION>
```

也可以用结构化格式：

```text
VPS_IP=<VPS_IP>
SSH_PORT=22
SSH_USER=root
SSH_AUTH=password
SSH_PASSWORD=<ROOT_PASSWORD>
OS=Ubuntu 24.04 LTS x64
REGION=<REGION>
CLIENT=FlClash
```

安全提醒：

- 密码能不贴到聊天就不贴。
- 如果已经贴了，也可以继续，但部署成功后必须改密码。
- 智能体应优先用密码完成首次 SSH，然后注入 SSH key，后续不再使用密码。
- README、报告、GitHub issue 里不要出现真实密码、Reality PrivateKey、完整客户端 YAML。

## 一句话启动提示词

在 Codex 或 Claude Code 中安装 skill 后，对智能体说：

```text
使用 vps-proxy-expert 帮我接管搭建个人代理 VPS。我已经买好服务器：
VPS_IP=<VPS_IP>
SSH_PORT=22
SSH_USER=root
SSH_AUTH=password
OS=Ubuntu 24.04 LTS x64
REGION=<REGION>
CLIENT=FlClash
请先做线路质量测试，通过后自动注入 SSH 密钥、部署 sing-box + VLESS Reality、生成 FlClash 配置，并带我完成验收和安全加固。密码我会在本地安全提供，不要写入任何文档。
```

如果你还没买 VPS：

```text
使用 vps-proxy-expert 带我从 0 开始购买和筛选 Vultr VPS，目标是在中国大陆访问 Google、YouTube、GitHub、Claude、ChatGPT。先帮我测机房，给出购买建议。
```

## 安装 Skill

本仓库的 skill 使用标准 `SKILL.md + references/ + scripts/` 结构。Claude Code 官方说明：skill 通过 `SKILL.md` 扩展 Claude 的能力，并会在相关任务中被调用；OpenAI API 也支持以 zip 形式引用 inline skill。参考链接见文末。

### Codex

把目录复制到 Codex skills 目录：

```text
skills/vps-proxy-expert
```

例如：

```powershell
Copy-Item -Recurse .\skills\vps-proxy-expert "$env:USERPROFILE\.codex\skills\vps-proxy-expert"
```

重启 Codex 或刷新 skill 后使用。

### Claude Code

把目录复制到 Claude skills 目录：

```bash
mkdir -p ~/.claude/skills
cp -R skills/vps-proxy-expert ~/.claude/skills/vps-proxy-expert
```

重启 Claude Code 或重新加载 skills。

## 完整流程

| 阶段 | 谁做 | 说明 |
|---|---|---|
| 1. 注册 VPS 账号 | 用户 | 注册、付款、实名认证等 |
| 2. 选择 VPS 配置 | 用户 + 智能体 | 智能体给购买建议 |
| 3. 创建 VPS | 用户 | 在控制台点击购买 |
| 4. 提供服务器信息 | 用户 | IP、root 用户、系统、登录方式 |
| 5. 线路质量测试 | 智能体 | ping、TCP、下载测试 |
| 6. SSH 接管 | 智能体 | 注入 SSH key，验证登录 |
| 7. 部署服务端 | 智能体 | sing-box + VLESS Reality |
| 8. 服务端验收 | 智能体 | 443、Reality 伪装、日志 |
| 9. 生成客户端 YAML | 智能体 | FlClash / Mihomo 配置 |
| 10. 导入 FlClash | 用户 | GUI 操作 |
| 11. 网站连通测试 | 智能体 + 用户 | Google、YouTube、GitHub、Claude、ChatGPT |
| 12. 安全收尾 | 智能体 + 用户 | 改密码、禁用密码登录 |
| 13. 生成验收报告 | 智能体 | 不含敏感信息 |

## 搭建完成后会得到什么配置

服务端部署成功后，智能体会生成两类信息：

| 类型 | 位置 | 用途 | 能不能公开 |
|---|---|---|---|
| 服务端私密参数 | VPS 的 `/root/.proxy-expert/keys.env` | 维护和恢复服务端 | 不能公开 |
| FlClash 客户端配置 | 本地 `flclash-vless-reality.yaml` | 导入 FlClash 使用 | 不能公开 |

给 FlClash 用的是一个 YAML 文件，通常叫：

```text
flclash-vless-reality.yaml
```

这个文件里面会包含：

```text
VPS IP
端口 443
UUID
Reality PublicKey
ShortID
分流规则
```

注意：

- FlClash 配置里只应该有 `PublicKey`，不应该有 `PrivateKey`。
- 这个 YAML 虽然不是 root 密码，但已经是可用节点配置，不要上传 GitHub、不要发到公开群。
- 如果你换 VPS、换 IP、换端口、重新生成 Reality 密钥，就要重新生成并导入 YAML。

## FlClash 导入教程

下面是给小白看的完整导入流程。不同版本 FlClash 的按钮文案可能略有差异，但入口通常都在 `配置` / `Profiles` 页面。

### 方式一：从文件导入

适合 Windows、macOS、Linux、Android。

1. 打开 FlClash。
2. 左侧或底部进入 `配置` / `Profiles`。
3. 点击右下角 `+`、`导入`、`新建` 或类似按钮。
4. 选择 `从文件导入` / `Import from file`。
5. 选择智能体生成的文件：

   ```text
   flclash-vless-reality.yaml
   ```

6. 导入后，在配置列表里点这个配置，选择 `启用` / `Use` / `Set as active`。
7. 进入 `代理` 页面。
8. 找到 `PROXY` 分组。
9. 选择你的节点，例如：

   ```text
   VPS-Reality
   ```

   不要选 `DIRECT`，`DIRECT` 表示直连，不走代理。

10. 回到 `仪表盘` / `Dashboard`。
11. 开启 `系统代理`。如果你希望所有软件都走代理，可以开启 `TUN`。
12. 模式选择 `规则` / `Rule`。

### 方式二：复制内容导入

如果 FlClash 不方便选文件，可以让智能体打开 YAML 内容，你手动复制。

1. 在 FlClash 进入 `配置` / `Profiles`。
2. 点击 `新建` / `导入`。
3. 选择 `从剪贴板`、`粘贴配置`、`编辑配置` 或类似入口。
4. 粘贴整个 YAML 内容。
5. 保存。
6. 启用该配置。

注意：复制时必须从第一行 `mixed-port: 7890` 开始，到最后一行 `- MATCH,PROXY` 结束，不能漏行。

## FlClash 导入后怎么看成功

成功信号：

- FlClash 的节点卡片显示延迟。
- `网络检测` 显示 VPS 的公网 IP。
- `PROXY` 组里选中了你的节点，不是 `DIRECT`。
- Google / GitHub 能打开。
- YouTube 能加载视频。

如果节点卡片显示延迟，例如 `150ms`、`200ms`，说明 FlClash 能连到 VPS。  
如果网络检测显示的是你的 VPS IP，说明当前出口已经切到 VPS。

### 导入后先测这几个网站

按这个顺序测，便于判断问题在哪：

```text
https://www.google.com
https://github.com
https://www.youtube.com
https://claude.ai
https://chatgpt.com
```

判断逻辑：

- Google 能打开：基础代理链路大概率成功。
- GitHub 能打开：常用 HTTPS 站点正常。
- YouTube 能打开但卡：多半是线路速度或丢包问题。
- Claude / ChatGPT 403 或验证码：可能是 VPS IP 风控，不一定是代理配置错误。

### 常见导入问题

| 现象 | 可能原因 | 处理 |
|---|---|---|
| 导入失败 | YAML 复制不完整或缩进坏了 | 用文件导入，或重新生成 YAML |
| 有节点但没有延迟 | VPS 443 不通、配置填错、服务没启动 | 让智能体重新验收 443 和 sing-box |
| 选了节点但网页不走代理 | 没开系统代理/TUN | 打开系统代理或 TUN |
| 网络检测不是 VPS IP | 还在直连或选了 DIRECT | 在 `PROXY` 里选择 VPS 节点 |
| SSH 连不上 VPS | 代理回环 | 确认规则第一条是 `IP-CIDR,<VPS_IP>/32,DIRECT,no-resolve` |

如果 Claude / ChatGPT 返回 `403` 或验证码，不一定是代理坏了，可能是 VPS 数据中心 IP 信誉问题。先确认 Google/GitHub 正常，再考虑换 IP、换机房或使用上游干净 IP。

## 机房测速

本仓库提供 Vultr 全机房测速脚本：

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\test-vultr-regions.ps1" -PingCount 20 -DownloadMaxSeconds 20
```

只测候选机房：

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\test-vultr-regions.ps1" `
  -OnlyRegions "Seattle","Silicon Valley","Chicago","Dallas","Los Angeles" `
  -PingCount 30 `
  -DownloadMaxSeconds 30
```

选择标准：

```text
丢包率优先，其次稳定性，再看延迟和下载速度。
```

`0%` 丢包、`200ms` 延迟通常比 `120ms` 延迟但 `10%` 丢包更好用。

## 常见问题

### 为什么服务启动了但 443 不通？

通常是防火墙只放行了 `22/tcp`。修复：

```bash
ufw allow 443/tcp
ufw reload
ufw status numbered
```

### 为什么 Google 能打开但 Claude / ChatGPT 不行？

这通常是出口 IP 信誉或区域风控，不一定是代理故障。普通 VPS 是数据中心 IP，AI 服务可能更敏感。

处理顺序：

1. 浏览器实际访问确认。
2. 换 VPS IP 或机房。
3. 换服务商。
4. 最后才考虑上游 SOCKS5 / 住宅 IP。

### 为什么网页打开卡，但测速下载还可以？

网页打开依赖很多 HTTPS 新连接。丢包会放大 TLS 握手时间，导致首屏卡顿。先测：

```powershell
ping -n 30 <VPS_IP>
curl.exe -x http://127.0.0.1:7890 -sS -o NUL -w "total=%{time_total}s start=%{time_starttransfer}s`n" --max-time 30 https://www.google.com/generate_204
```

如果丢包超过 `5%`，优先换机房。

## 发布前检查

发布到 GitHub 前确认：

- `.gitignore` 生效。
- 没有提交 `_sandbox/`。
- 没有提交 root 密码。
- 没有提交 Reality PrivateKey。
- 没有提交真实可用的 FlClash YAML。
- README 中所有敏感值都是占位符。

## 参考

- [Claude Code Skills](https://docs.anthropic.com/en/docs/claude-code/skills)
- [OpenAI API Skills](https://developers.openai.com/api/docs/guides/tools-skills)
- [Vultr FAQ / Speed Tests](https://www.vultr.com/resources/faq/?query=speed)

## License

MIT
