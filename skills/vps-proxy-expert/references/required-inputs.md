# Required Inputs And Startup Contract

## Minimum Inputs

Ask the user to prepare these values from the VPS provider console:

```text
VPS_IP=<public IPv4>
SSH_PORT=22
SSH_USER=root
SSH_AUTH=password or key
SSH_PASSWORD=<do not paste if avoidable; use local file or prompt when possible>
SSH_KEY_PATH=<only when SSH_AUTH=key>
OS=Ubuntu 24.04 LTS x64 or Ubuntu 22.04 LTS x64
REGION=<provider region, e.g. Los Angeles>
CLIENT=FlClash
```

If the user is a beginner and already pasted console details, proceed without shaming. Say:

```text
我已拿到必要信息。密码属于敏感信息，后续不会复述；部署完成后会带你改密码并禁用密码登录。
```

## Optional Inputs

```text
SNI_DOMAIN=www.apple.com
LISTEN_PORT=443
NODE_NAME=<friendly name shown in FlClash>
PLAN=A
```

Current public workflow only implements:

- `PLAN=A`: VPS direct outbound. Best first step and easiest to debug.

Future extension:

- `PLAN=B`: all traffic through upstream SOCKS5.
- `PLAN=C`: AI domains through upstream clean IP, general sites direct.

## What The Agent Can Fully Take Over

Once the VPS exists and SSH credentials work, the agent can take over:

- local network quality test
- SSH key generation and public key injection
- sing-box installation
- Reality key generation
- server config creation
- systemd service setup
- UFW firewall opening
- BBR and fail2ban setup
- server validation
- FlClash YAML generation
- command-line connectivity tests
- acceptance report generation
- SSH hardening guidance

## What Still Requires The User

- Registering the VPS provider account.
- Paying or binding payment method.
- Clicking purchase/deploy in the provider UI.
- Copying a one-time password if the provider does not expose an API to the agent.
- Importing YAML into FlClash GUI.
- Confirming browser-based login behavior for Claude/ChatGPT.

## Sensitive Information Policy

Never put these in README, reports, examples, or Git commits:

- root password
- SSH private key
- Reality `PrivateKey`
- complete real client YAML
- payment screenshots
- provider account email

If a password appears in chat, treat it as exposed. Finish key-based access, then rotate it.

