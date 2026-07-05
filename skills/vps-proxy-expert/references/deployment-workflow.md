# Deployment Workflow

## Local Work Directory

Create a private working directory:

```text
_sandbox/proxy-work/<YYYY-MM-DD-provider-region>/
```

Store generated YAML and transient public parameters there. Do not commit it.

## SSH Key Takeover

Generate a dedicated local key if none exists:

```powershell
ssh-keygen --% -t ed25519 -f C:\Users\<USER>\.ssh\proxy_expert_<VPS_IP>_ed25519 -N "" -C proxy-expert-auto
```

Inject the public key using the available method:

- `ssh-copy-id` / `sshpass` when available.
- Python `paramiko` from a local virtual environment.
- Provider console only if automation fails.

Verify:

```powershell
ssh -i C:\Users\<USER>\.ssh\proxy_expert_<VPS_IP>_ed25519 -p 22 root@<VPS_IP> "echo KEY_LOGIN_OK && lsb_release -a"
```

After this succeeds, stop using password login.

## Run Deployment Script

Copy `scripts/deploy-sing-box-reality.sh` to the VPS, then run:

```bash
VPS_IP=<VPS_IP> SNI_DOMAIN=www.apple.com LISTEN_PORT=443 bash deploy-sing-box-reality.sh
```

Expected final output:

```text
VPS_IP=<VPS_IP>
PORT=443
SNI_DOMAIN=www.apple.com
UUID=<UUID>
PUBLIC_KEY=<PUBLIC_KEY>
SHORT_ID=<SHORT_ID>
```

Only these public client parameters should be copied back for YAML generation.

## Server Validation

From local Windows:

```powershell
Test-NetConnection -ComputerName <VPS_IP> -Port 443
```

Expected:

```text
TcpTestSucceeded : True
```

Reality camouflage:

```powershell
curl.exe -sI --resolve "www.apple.com:443:<VPS_IP>" https://www.apple.com/ -k --max-time 20
```

Expected:

```text
HTTP/1.1 200 OK
Server: Apple
```

On VPS:

```bash
systemctl is-active sing-box
systemctl is-active fail2ban
ufw status numbered
tail -40 /var/log/sing-box/sing-box.log
```

Expected:

- `sing-box` active
- `fail2ban` active or explain if inactive
- `22/tcp` and `443/tcp` allowed
- log includes `tcp server started at 0.0.0.0:443`

## SSH Hardening Closeout

If password appeared in chat or logs:

```bash
passwd root
```

Only after key login is confirmed, edit `/etc/ssh/sshd_config`:

```text
PermitRootLogin prohibit-password
PasswordAuthentication no
PubkeyAuthentication yes
```

Then:

```bash
systemctl restart ssh
```

Keep one SSH session open while testing a new login.

