# Troubleshooting

## 443 Not Reachable

Symptoms:

- `systemctl is-active sing-box` is active.
- `Test-NetConnection <VPS_IP> -Port 443` fails.

Likely cause: firewall only allows `22/tcp`.

Fix:

```bash
ufw allow 443/tcp
ufw reload
ufw status numbered
```

## Reality Camouflage Fails

Test:

```powershell
curl.exe -sI --resolve "www.apple.com:443:<VPS_IP>" https://www.apple.com/ -k --max-time 20
```

If timeout:

- sing-box not listening
- firewall blocks 443
- VPS provider firewall blocks 443

If no Apple response:

- SNI mismatch
- Reality config mismatch
- wrong port

## FlClash Shows Node But Browser Does Not Work

Check:

- Is the profile enabled?
- Is `PROXY` selecting the VPS node, not `DIRECT`?
- Is system proxy or TUN enabled?
- Is another VPN/proxy app also running?
- Is the VPS IP direct rule first?

## Google/GitHub Slow

Measure:

```powershell
ping -n 30 <VPS_IP>
curl.exe -x http://127.0.0.1:7890 -sS -o NUL -w "total=%{time_total}s tls=%{time_appconnect}s start=%{time_starttransfer}s`n" --max-time 30 https://www.google.com/generate_204
```

If packet loss is `>5%`, recommend trying another VPS region. Web browsing is sensitive to loss because every HTTPS handshake can be delayed by retransmission.

## YouTube Can Open But Buffers

Run a 100MB download test through proxy:

```powershell
curl.exe -x http://127.0.0.1:7890 -sS -L -o NUL -w "total=%{time_total}s speed=%{speed_download}Bps`n" --max-time 180 https://cachefly.cachefly.net/100mb.test
```

For 1080p, stable `15-25 Mbps` is usually comfortable. Packet loss can still make startup slow.

## Claude / ChatGPT 403 Or Challenge

If Google/GitHub work but Claude/ChatGPT returns `403`, the proxy may be technically working. This can be IP reputation or region policy.

Options:

1. Test in browser.
2. Rotate VPS IP or try another region/provider.
3. Only after general networking is stable, consider an upstream clean SOCKS5 or residential IP.

Do not present upstream IP as a first step. It adds cost and complexity.

