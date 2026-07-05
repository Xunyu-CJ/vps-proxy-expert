#!/usr/bin/env python3
import argparse
from pathlib import Path


TEMPLATE = """mixed-port: 7890
allow-lan: false
mode: rule
log-level: info
ipv6: false

dns:
  enable: true
  ipv6: false
  enhanced-mode: fake-ip
  fake-ip-range: 198.18.0.1/16
  nameserver:
    - 223.5.5.5
    - 119.29.29.29
  fallback:
    - https://1.1.1.1/dns-query
    - https://dns.google/dns-query
  fallback-filter:
    geoip: true
    geoip-code: CN

proxies:
  - name: "{node_name}"
    type: vless
    server: {vps_ip}
    port: {port}
    uuid: {uuid}
    network: tcp
    udp: false
    tls: true
    flow: xtls-rprx-vision
    servername: {sni_domain}
    reality-opts:
      public-key: {public_key}
      short-id: {short_id}
    client-fingerprint: chrome

proxy-groups:
  - name: "PROXY"
    type: select
    proxies:
      - "{node_name}"
      - DIRECT

rules:
  - IP-CIDR,{vps_ip}/32,DIRECT,no-resolve
  - IP-CIDR,127.0.0.0/8,DIRECT,no-resolve
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - IP-CIDR,10.0.0.0/8,DIRECT,no-resolve
  - IP-CIDR,172.16.0.0/12,DIRECT,no-resolve
  - GEOIP,CN,DIRECT
  - DOMAIN-SUFFIX,cn,DIRECT
  - MATCH,PROXY
"""


def main() -> None:
    parser = argparse.ArgumentParser(description="Render FlClash/Mihomo VLESS Reality YAML.")
    parser.add_argument("--vps-ip", required=True)
    parser.add_argument("--uuid", required=True)
    parser.add_argument("--public-key", required=True)
    parser.add_argument("--short-id", required=True)
    parser.add_argument("--sni-domain", default="www.apple.com")
    parser.add_argument("--port", type=int, default=443)
    parser.add_argument("--node-name", default="VPS-Reality")
    parser.add_argument("--out", default="flclash-vless-reality.yaml")
    args = parser.parse_args()

    content = TEMPLATE.format(
        vps_ip=args.vps_ip,
        uuid=args.uuid,
        public_key=args.public_key,
        short_id=args.short_id,
        sni_domain=args.sni_domain,
        port=args.port,
        node_name=args.node_name,
    )

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True) if out.parent != Path(".") else None
    out.write_text(content, encoding="utf-8")
    print(f"FlClash config generated: {out}")
    print("Do not publish this file; it contains usable client credentials.")


if __name__ == "__main__":
    main()
