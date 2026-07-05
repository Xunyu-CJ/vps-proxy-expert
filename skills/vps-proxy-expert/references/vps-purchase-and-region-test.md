# VPS Purchase And Region Test

## Recommended First VPS

Use a cheap hourly-billed VPS for the first attempt:

| Field | Recommendation |
|---|---|
| Provider | Vultr or similar hourly-billed VPS provider |
| Product | Cloud Compute / Shared CPU |
| Plan | 1 vCPU / 1GB RAM |
| OS | Ubuntu 24.04 LTS x64 or Ubuntu 22.04 LTS x64 |
| IPv4 | Required |
| IPv6 | Optional |
| Backups | Off for testing |
| DDoS add-on | Off for testing |
| Hostname | `proxy-01` |

For Vultr, stopped instances can still bill. Tell users to `Destroy` test instances they no longer need.

## Region Testing Logic

For users in mainland China, do not trust geography alone. Packet loss matters more than raw latency.

Decision order:

```text
packet loss < stability < latency < download speed
```

Rules of thumb:

- `<3%` loss: good candidate.
- `3-5%` loss: usable but monitor.
- `>5%` loss: web browsing can feel stuck; recommend another region.
- Low latency with high loss is worse than moderate latency with zero loss.

## Use The Region Test Script

If the repository root is available, use:

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\test-vultr-regions.ps1" -PingCount 20 -DownloadMaxSeconds 20
```

For candidate long test:

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\test-vultr-regions.ps1" `
  -OnlyRegions "Seattle","Silicon Valley","Chicago","Dallas","Los Angeles" `
  -PingCount 30 `
  -DownloadMaxSeconds 30
```

If only the skill folder is installed, use the bundled copy of the script if present, or manually run:

```powershell
ping -n 30 <VPS_IP>
Test-NetConnection -ComputerName <VPS_IP> -Port 22
```

## Official Test Node vs Real VPS

Explain this clearly:

- Official test nodes help filter regions.
- The real purchased VPS IP is the final truth.
- Same city can still differ by IP range, route, and time of day.

Final choice must use:

```text
real VPS IP packet loss
real VPS TCP 443 connection time
real proxy access to Google/GitHub first-byte time
```

