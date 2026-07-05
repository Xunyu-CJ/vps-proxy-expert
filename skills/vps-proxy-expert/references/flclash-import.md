# FlClash Import

## What The User Receives

After server deployment, generate a local client file:

```text
flclash-vless-reality.yaml
```

Explain to beginners:

- This YAML file is the FlClash subscription/profile config.
- It is imported into FlClash, not uploaded to the VPS.
- It contains usable node credentials, so do not publish it.
- It contains `PublicKey`, not `PrivateKey`.
- If the VPS IP or Reality keys change, regenerate and re-import this file.

## Required Client Values

Use only public client parameters:

```text
VPS_IP=<VPS_IP>
PORT=443
UUID=<UUID>
PUBLIC_KEY=<PUBLIC_KEY>
SHORT_ID=<SHORT_ID>
SNI_DOMAIN=www.apple.com
```

Never use `PrivateKey` in FlClash.

## Required YAML Fields

```yaml
proxies:
  - name: "VPS-Reality"
    type: vless
    server: <VPS_IP>
    port: 443
    uuid: <UUID>
    network: tcp
    udp: false
    tls: true
    flow: xtls-rprx-vision
    servername: www.apple.com
    reality-opts:
      public-key: <PUBLIC_KEY>
      short-id: <SHORT_ID>
    client-fingerprint: chrome
```

The first rule must direct the VPS IP:

```yaml
rules:
  - IP-CIDR,<VPS_IP>/32,DIRECT,no-resolve
```

This prevents proxy loopback when the system proxy or TUN is enabled.

## Generate YAML With Script

Cross-platform:

```bash
python3 render-flclash-config.py \
  --vps-ip <VPS_IP> \
  --uuid <UUID> \
  --public-key <PUBLIC_KEY> \
  --short-id <SHORT_ID> \
  --node-name "VPS-Reality" \
  --out ./flclash-vless-reality.yaml
```

Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File ".\render-flclash-config.ps1" `
  -VpsIp <VPS_IP> `
  -Uuid <UUID> `
  -PublicKey <PUBLIC_KEY> `
  -ShortId <SHORT_ID> `
  -NodeName "VPS-Reality" `
  -OutFile ".\flclash-vless-reality.yaml"
```

## GUI Import Steps

Tell the user:

### Import from file

1. Open FlClash.
2. Go to `配置` / `Profiles`.
3. Click `+`, `导入`, `新建`, or the equivalent import button.
4. Choose `从文件导入` / `Import from file`.
5. Select `flclash-vless-reality.yaml`.
6. Enable the imported profile.
7. Go to `代理`.
8. In `PROXY`, select the VPS node, not `DIRECT`.
9. Go to `仪表盘` / `Dashboard`.
10. Enable `系统代理`. Enable `TUN` only when the user wants all apps to go through proxy.
11. Keep mode as `Rule`.

### Import by paste

Use this only when file import is inconvenient:

1. Open `配置` / `Profiles`.
2. Click `新建` / `导入`.
3. Choose clipboard, paste, or edit config.
4. Paste the full YAML, from `mixed-port: 7890` to `- MATCH,PROXY`.
5. Save and enable the profile.

Success signals:

- Node card shows latency.
- Network detection shows the VPS IP.
- Google/GitHub can open.

Beginner explanation:

- `DIRECT` means direct connection and does not use the VPS.
- `PROXY` is the group that chooses whether traffic uses the VPS node.
- The VPS node card showing latency means FlClash can reach the server.
- Network detection showing the VPS IP means the proxy exit is active.

Common import problems:

| Symptom | Likely cause | Action |
|---|---|---|
| YAML import fails | incomplete copy or broken indentation | import from file or regenerate YAML |
| Node has no latency | 443 blocked, wrong key, service down | revalidate server |
| Browser still direct | system proxy/TUN off | enable system proxy or TUN |
| Network detection not VPS IP | selected `DIRECT` or inactive profile | select VPS node in `PROXY` |
| SSH to VPS breaks after enabling proxy | missing VPS direct rule | ensure first rule is `IP-CIDR,<VPS_IP>/32,DIRECT,no-resolve` |

## Command-Line Tests

```powershell
curl.exe -x http://127.0.0.1:7890 -sS -o NUL -w "http=%{http_code} total=%{time_total}s start=%{time_starttransfer}s`n" --max-time 30 https://www.google.com/generate_204

curl.exe -x http://127.0.0.1:7890 -sS -L -o NUL -w "http=%{http_code} total=%{time_total}s start=%{time_starttransfer}s speed=%{speed_download}Bps`n" --max-time 30 https://github.com/
```

Interpretation:

- Google `204`: proxy path works.
- GitHub `200`: proxy and TLS work.
- Claude/ChatGPT `403`: may be IP reputation/challenge; confirm in browser.
