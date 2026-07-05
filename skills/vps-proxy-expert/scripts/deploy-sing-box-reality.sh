#!/usr/bin/env bash
set -euo pipefail

# Run this script on a fresh Ubuntu VPS as root.
# Required environment:
#   VPS_IP=<public IPv4>
# Optional environment:
#   SNI_DOMAIN=www.apple.com
#   LISTEN_PORT=443
#   SING_BOX_VERSION=latest

if [ "$(id -u)" != "0" ]; then
  echo "ERROR: run as root" >&2
  exit 1
fi

VPS_IP="${VPS_IP:-}"
SNI_DOMAIN="${SNI_DOMAIN:-www.apple.com}"
LISTEN_PORT="${LISTEN_PORT:-443}"
SING_BOX_VERSION="${SING_BOX_VERSION:-latest}"

if [ -z "$VPS_IP" ]; then
  echo "ERROR: VPS_IP is required" >&2
  exit 1
fi

echo "==> Installing dependencies"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y curl wget tar ca-certificates fail2ban ufw

echo "==> Installing sing-box"
ARCH="$(uname -m | sed 's/x86_64/amd64/;s/aarch64/arm64/')"
if [ "$SING_BOX_VERSION" = "latest" ]; then
  SING_BOX_VERSION="$(
    curl -fsSL https://api.github.com/repos/SagerNet/sing-box/releases/latest \
      | sed -n 's/.*"tag_name": "v\([^"]*\)".*/\1/p' \
      | head -1
  )"
fi
test -n "$SING_BOX_VERSION"
cd /tmp
rm -rf "sing-box-${SING_BOX_VERSION}-linux-${ARCH}" "sing-box-${SING_BOX_VERSION}-linux-${ARCH}.tar.gz"
wget -q "https://github.com/SagerNet/sing-box/releases/download/v${SING_BOX_VERSION}/sing-box-${SING_BOX_VERSION}-linux-${ARCH}.tar.gz"
tar -xzf "sing-box-${SING_BOX_VERSION}-linux-${ARCH}.tar.gz"
install -m 0755 "sing-box-${SING_BOX_VERSION}-linux-${ARCH}/sing-box" /usr/local/bin/sing-box
/usr/local/bin/sing-box version

echo "==> Generating Reality keys"
KEYPAIR="$(/usr/local/bin/sing-box generate reality-keypair)"
PRIVATE_KEY="$(printf '%s\n' "$KEYPAIR" | awk -F': ' '/PrivateKey/ {print $2}')"
PUBLIC_KEY="$(printf '%s\n' "$KEYPAIR" | awk -F': ' '/PublicKey/ {print $2}')"
UUID="$(/usr/local/bin/sing-box generate uuid)"
SHORT_ID="$(/usr/local/bin/sing-box generate rand --hex 8)"

if [ -z "$PRIVATE_KEY" ] || [ -z "$PUBLIC_KEY" ] || [ -z "$UUID" ] || [ -z "$SHORT_ID" ]; then
  echo "ERROR: failed to generate Reality parameters" >&2
  exit 1
fi

echo "==> Writing sing-box config"
mkdir -p /etc/sing-box /var/log/sing-box /var/lib/sing-box /root/.proxy-expert
chmod 700 /root/.proxy-expert

cat > /etc/sing-box/config.json <<JSON
{
  "log": {
    "level": "info",
    "timestamp": true,
    "output": "/var/log/sing-box/sing-box.log"
  },
  "inbounds": [
    {
      "type": "vless",
      "tag": "vless-in",
      "listen": "0.0.0.0",
      "listen_port": ${LISTEN_PORT},
      "users": [
        {
          "uuid": "${UUID}",
          "flow": "xtls-rprx-vision"
        }
      ],
      "tls": {
        "enabled": true,
        "server_name": "${SNI_DOMAIN}",
        "reality": {
          "enabled": true,
          "handshake": {
            "server": "${SNI_DOMAIN}",
            "server_port": 443
          },
          "private_key": "${PRIVATE_KEY}",
          "short_id": ["${SHORT_ID}"]
        }
      }
    }
  ],
  "outbounds": [
    {
      "type": "direct",
      "tag": "direct"
    }
  ],
  "route": {
    "final": "direct"
  }
}
JSON

/usr/local/bin/sing-box check -c /etc/sing-box/config.json

cat > /root/.proxy-expert/keys.env <<EOF
VPS_IP=${VPS_IP}
SNI_DOMAIN=${SNI_DOMAIN}
LISTEN_PORT=${LISTEN_PORT}
UUID=${UUID}
PRIVATE_KEY=${PRIVATE_KEY}
PUBLIC_KEY=${PUBLIC_KEY}
SHORT_ID=${SHORT_ID}
SING_BOX_VERSION=${SING_BOX_VERSION}
EOF
chmod 600 /root/.proxy-expert/keys.env

echo "==> Installing systemd service"
cat > /etc/systemd/system/sing-box.service <<'EOF'
[Unit]
Description=sing-box service
Documentation=https://sing-box.sagernet.org
After=network.target nss-lookup.target

[Service]
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW
ExecStart=/usr/local/bin/sing-box -D /var/lib/sing-box -C /etc/sing-box run
ExecReload=/bin/kill -HUP $MAINPID
Restart=on-failure
RestartSec=10s
LimitNOFILE=infinity

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable sing-box
systemctl restart sing-box
sleep 2
systemctl is-active sing-box

echo "==> Opening firewall ports"
ufw allow 22/tcp >/dev/null || true
ufw allow "${LISTEN_PORT}/tcp" >/dev/null || true
ufw --force enable >/dev/null || true
ufw reload >/dev/null || true

echo "==> Enabling BBR"
modprobe tcp_bbr || true
grep -qxF tcp_bbr /etc/modules-load.d/modules.conf 2>/dev/null || echo tcp_bbr >> /etc/modules-load.d/modules.conf
cat > /etc/sysctl.d/99-bbr.conf <<'EOF'
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF
sysctl -p /etc/sysctl.d/99-bbr.conf >/dev/null || true

echo "==> Configuring fail2ban"
cat > /etc/fail2ban/jail.local <<'EOF'
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 3

[sshd]
enabled = true
EOF
systemctl restart fail2ban || true

echo "==> Public client parameters"
cat <<EOF
VPS_IP=${VPS_IP}
PORT=${LISTEN_PORT}
SNI_DOMAIN=${SNI_DOMAIN}
UUID=${UUID}
PUBLIC_KEY=${PUBLIC_KEY}
SHORT_ID=${SHORT_ID}
EOF

echo "==> Private key stored on VPS at /root/.proxy-expert/keys.env"
echo "==> Deployment complete"
