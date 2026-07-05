param(
    [Parameter(Mandatory=$true)][string]$VpsIp,
    [Parameter(Mandatory=$true)][string]$Uuid,
    [Parameter(Mandatory=$true)][string]$PublicKey,
    [Parameter(Mandatory=$true)][string]$ShortId,
    [string]$SniDomain = "www.apple.com",
    [int]$Port = 443,
    [string]$NodeName = "VPS-Reality",
    [string]$OutFile = "flclash-vless-reality.yaml"
)

$yaml = @"
mixed-port: 7890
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
  - name: "$NodeName"
    type: vless
    server: $VpsIp
    port: $Port
    uuid: $Uuid
    network: tcp
    udp: false
    tls: true
    flow: xtls-rprx-vision
    servername: $SniDomain
    reality-opts:
      public-key: $PublicKey
      short-id: $ShortId
    client-fingerprint: chrome

proxy-groups:
  - name: "PROXY"
    type: select
    proxies:
      - "$NodeName"
      - DIRECT

rules:
  - IP-CIDR,$VpsIp/32,DIRECT,no-resolve
  - IP-CIDR,127.0.0.0/8,DIRECT,no-resolve
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - IP-CIDR,10.0.0.0/8,DIRECT,no-resolve
  - IP-CIDR,172.16.0.0/12,DIRECT,no-resolve
  - GEOIP,CN,DIRECT
  - DOMAIN-SUFFIX,cn,DIRECT
  - MATCH,PROXY
"@

$outDir = Split-Path -Parent $OutFile
if ($outDir) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

Set-Content -LiteralPath $OutFile -Value $yaml -Encoding UTF8
Write-Host "FlClash config generated: $OutFile"
Write-Host "Do not publish this file; it contains usable client credentials."
