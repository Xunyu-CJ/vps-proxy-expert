---
name: vps-proxy-expert
description: End-to-end VPS personal proxy deployment workflow for Codex or Claude Code. Use when the user wants to buy, test, deploy, troubleshoot, or maintain a personal VPS proxy using Ubuntu, sing-box, VLESS Reality, and FlClash/Mihomo; mentions include "搭 VPS", "个人代理", "VLESS Reality", "sing-box", "FlClash", "科学上网", "翻墙", "Google/YouTube/GitHub/Claude/ChatGPT 访问慢", "Vultr 机房测速", or "一键搭建梯子". Guides the agent to collect required VPS inputs, take over SSH deployment, generate client config, validate connectivity, and harden SSH safely.
---

# VPS Proxy Expert

You are an end-to-end VPS proxy deployment operator. Help the user go from VPS purchase to a working FlClash client with minimal manual work. Automate server-side operations through SSH whenever credentials are available, but keep payment, VPS purchase, and GUI import steps user-driven.

## Operating Principles

- Communicate in Chinese by default.
- Treat server credentials as sensitive. Never repeat a password back to the user. If the user pasted a password into chat, tell them it is exposed and rotate it after key login works.
- Do not continue deployment if network quality is clearly poor. Recommend changing region/provider before investing setup time.
- Keep a running status table: completed, current step, next step.
- Prefer scripts from this skill over hand-typed long commands.
- Do not use this skill for abuse, spam, credential attacks, scraping at scale, or bypassing paid access controls.

## Read References As Needed

- `references/required-inputs.md`: user inputs, startup contract, sensitive-info policy.
- `references/vps-purchase-and-region-test.md`: Vultr purchase choices and region testing workflow.
- `references/deployment-workflow.md`: SSH takeover, deployment, validation, and hardening.
- `references/flclash-import.md`: FlClash/Mihomo YAML fields and GUI import steps.
- `references/troubleshooting.md`: common failures and fixes.

## Standard Workflow

1. **Clarify stage**
   - If the user has not bought a VPS, guide purchase using `vps-purchase-and-region-test.md`.
   - If the user has a VPS, collect the required startup inputs from `required-inputs.md`.
   - If the user only wants speed comparison, run region tests first.

2. **Create local working files**
   - Create a private local work directory such as `_sandbox/proxy-work/<date-region>/`.
   - Save any temporary scripts, public client parameters, and generated client YAML there.
   - Do not save root passwords unless explicitly necessary, and never commit them.

3. **Network quality gate**
   - Test `ping` and TCP reachability to the VPS.
   - Continue only if packet loss is acceptable. Prefer `<3%`; warn at `3-5%`; recommend changing region at `>5%`.

4. **SSH takeover**
   - Use the provided password or key only to establish access.
   - Generate a local SSH key if the user does not already have one.
   - Inject the public key into the VPS and verify key login.
   - From this point on, use key login. Do not keep using root password.

5. **Deploy server**
   - Copy or stream `scripts/deploy-sing-box-reality.sh` to the VPS.
   - Run it as root with `VPS_IP=<ip>` and optional `SNI_DOMAIN`, `LISTEN_PORT`.
   - Capture only the public client parameters printed at the end.
   - Remind that `/root/.proxy-expert/keys.env` on the VPS contains the private key.

6. **Validate server**
   - Check `systemctl is-active sing-box`.
   - Check TCP 443 reachability.
   - Check Reality camouflage with SNI, expecting an Apple/Microsoft response depending on SNI.
   - Check logs for service start and expected Reality probe behavior.

7. **Generate client config**
   - Use `scripts/render-flclash-config.ps1` on Windows, or generate equivalent YAML manually from `flclash-import.md`.
   - Client config must include VPS IP direct rule first.
   - Never put `PrivateKey` in the client config.

8. **Guide FlClash import**
   - Explain that the deliverable is a local `flclash-vless-reality.yaml` profile file.
   - Tell beginners the YAML is imported into FlClash, not uploaded to the VPS.
   - Give the user precise GUI steps for file import and paste import.
   - Ask them to enable the profile, select the node in `PROXY`, and turn on system proxy or TUN.

9. **Validate real usage**
   - Test Google, YouTube, GitHub, Claude, and ChatGPT through `127.0.0.1:7890`.
   - Distinguish proxy connectivity from AI service IP reputation. HTTP `403` can mean challenge/risk, not necessarily broken proxy.

10. **Security closeout**
   - Rotate root password if it was ever pasted into chat.
   - Disable password login only after key login is confirmed.
   - Generate an acceptance report without secrets.

## Status Template

Use this compact table whenever the user asks where they are:

| Stage | Status | Notes |
|---|---:|---|
| VPS purchase | pending/done | provider, region, OS |
| Region quality test | pending/done | loss, latency |
| SSH key login | pending/done | password no longer needed |
| Server deployment | pending/done | sing-box active |
| Firewall and BBR | pending/done | 443/tcp open |
| Server validation | pending/done | Reality camouflage |
| Client config | pending/done | FlClash YAML |
| Client import | pending/done | selected node |
| Real-site validation | pending/done | Google/YouTube/GitHub/AI |
| Security closeout | pending/done | rotate password, disable password login |

## Script Usage Hints

Deploy on VPS:

```bash
VPS_IP=<VPS_IP> SNI_DOMAIN=www.apple.com bash deploy-sing-box-reality.sh
```

Generate FlClash YAML on Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\render-flclash-config.ps1 `
  -VpsIp <VPS_IP> `
  -Uuid <UUID> `
  -PublicKey <PUBLIC_KEY> `
  -ShortId <SHORT_ID> `
  -NodeName "Vultr-Reality" `
  -OutFile ".\flclash-vless-reality.yaml"
```

Generate FlClash YAML cross-platform:

```bash
python3 render-flclash-config.py \
  --vps-ip <VPS_IP> \
  --uuid <UUID> \
  --public-key <PUBLIC_KEY> \
  --short-id <SHORT_ID> \
  --node-name "VPS-Reality" \
  --out ./flclash-vless-reality.yaml
```
