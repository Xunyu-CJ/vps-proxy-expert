param(
    [int]$PingCount = 20,
    [int]$PingTimeoutMs = 2000,
    [int]$DownloadMaxSeconds = 20,
    [string[]]$OnlyRegions = @(),
    [string]$OutCsv = ""
)

$ErrorActionPreference = "Continue"

$regions = @(
    [PSCustomObject]@{ Region = "Tokyo"; Host = "hnd-jp-ping.vultr.com"; TestFile = "https://hnd-jp-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Bangalore"; Host = "blr-in-ping.vultr.com"; TestFile = "https://blr-in-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Delhi NCR"; Host = "del-in-ping.vultr.com"; TestFile = "https://del-in-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Mumbai"; Host = "bom-in-ping.vultr.com"; TestFile = "https://bom-in-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Osaka"; Host = "osk-jp-ping.vultr.com"; TestFile = "https://osk-jp-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Seoul"; Host = "sel-kor-ping.vultr.com"; TestFile = "https://sel-kor-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Singapore"; Host = "sgp-ping.vultr.com"; TestFile = "https://sgp-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Tel Aviv"; Host = "tlv-il-ping.vultr.com"; TestFile = "https://tlv-il-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "London"; Host = "lon-gb-ping.vultr.com"; TestFile = "https://lon-gb-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Amsterdam"; Host = "ams-nl-ping.vultr.com"; TestFile = "https://ams-nl-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Frankfurt"; Host = "fra-de-ping.vultr.com"; TestFile = "https://fra-de-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Madrid"; Host = "mad-es-ping.vultr.com"; TestFile = "https://mad-es-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Manchester"; Host = "man-uk-ping.vultr.com"; TestFile = "https://man-uk-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Milan"; Host = "mxp-it-ping.vultr.com"; TestFile = "https://mxp-it-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Paris"; Host = "par-fr-ping.vultr.com"; TestFile = "https://par-fr-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Stockholm"; Host = "sto-se-ping.vultr.com"; TestFile = "https://sto-se-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Warsaw"; Host = "waw-pl-ping.vultr.com"; TestFile = "https://waw-pl-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "New York (NJ)"; Host = "nj-us-ping.vultr.com"; TestFile = "https://nj-us-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Atlanta"; Host = "ga-us-ping.vultr.com"; TestFile = "https://ga-us-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Chicago"; Host = "il-us-ping.vultr.com"; TestFile = "https://il-us-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Dallas"; Host = "tx-us-ping.vultr.com"; TestFile = "https://tx-us-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Los Angeles"; Host = "lax-ca-us-ping.vultr.com"; TestFile = "https://lax-ca-us-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Mexico City"; Host = "mex-mx-ping.vultr.com"; TestFile = "https://mex-mx-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Miami"; Host = "fl-us-ping.vultr.com"; TestFile = "https://fl-us-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Seattle"; Host = "wa-us-ping.vultr.com"; TestFile = "https://wa-us-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Silicon Valley"; Host = "sjo-ca-us-ping.vultr.com"; TestFile = "https://sjo-ca-us-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Toronto"; Host = "tor-ca-ping.vultr.com"; TestFile = "https://tor-ca-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Sydney"; Host = "syd-au-ping.vultr.com"; TestFile = "https://syd-au-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Melbourne"; Host = "mel-au-ping.vultr.com"; TestFile = "https://mel-au-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Johannesburg"; Host = "jnb-za-ping.vultr.com"; TestFile = "https://jnb-za-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "São Paulo"; Host = "sao-br-ping.vultr.com"; TestFile = "https://sao-br-ping.vultr.com/vultr.com.100MB.bin" },
    [PSCustomObject]@{ Region = "Santiago"; Host = "scl-cl-ping.vultr.com"; TestFile = "https://scl-cl-ping.vultr.com/vultr.com.100MB.bin" }
)

if ($OnlyRegions.Count -gt 0) {
    $wanted = @{}
    foreach ($name in $OnlyRegions) {
        $wanted[$name.ToLowerInvariant()] = $true
    }
    $regions = @($regions | Where-Object { $wanted.ContainsKey($_.Region.ToLowerInvariant()) })
    if ($regions.Count -eq 0) {
        throw "No regions matched -OnlyRegions. Check the region names."
    }
}

function Test-PingStats {
    param(
        [string]$HostName,
        [int]$Count,
        [int]$TimeoutMs
    )

    $ping = [System.Net.NetworkInformation.Ping]::new()
    $times = New-Object System.Collections.Generic.List[double]
    $success = 0

    for ($i = 0; $i -lt $Count; $i++) {
        try {
            $reply = $ping.Send($HostName, $TimeoutMs)
            if ($reply.Status -eq [System.Net.NetworkInformation.IPStatus]::Success) {
                $success++
                $times.Add([double]$reply.RoundtripTime)
            }
        } catch {
        }
        Start-Sleep -Milliseconds 120
    }

    $lossPct = [Math]::Round((($Count - $success) / [double]$Count) * 100, 2)
    if ($times.Count -gt 0) {
        $avg = [Math]::Round(($times | Measure-Object -Average).Average, 1)
        $min = [Math]::Round(($times | Measure-Object -Minimum).Minimum, 1)
        $max = [Math]::Round(($times | Measure-Object -Maximum).Maximum, 1)
    } else {
        $avg = $null
        $min = $null
        $max = $null
    }

    [PSCustomObject]@{
        PingSuccess = $success
        PingSent = $Count
        LossPct = $lossPct
        AvgPingMs = $avg
        MinPingMs = $min
        MaxPingMs = $max
    }
}

function Test-TcpConnect {
    param(
        [string]$HostName,
        [int]$Port = 443,
        [int]$TimeoutMs = 5000
    )

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $ok = $false
    try {
        $client = [System.Net.Sockets.TcpClient]::new()
        $iar = $client.BeginConnect($HostName, $Port, $null, $null)
        if ($iar.AsyncWaitHandle.WaitOne($TimeoutMs)) {
            $client.EndConnect($iar)
            $ok = $true
        }
        $client.Close()
    } catch {
        $ok = $false
    }
    $sw.Stop()

    [PSCustomObject]@{
        Tcp443Ok = $ok
        Tcp443Ms = if ($ok) { [Math]::Round($sw.Elapsed.TotalMilliseconds, 1) } else { $null }
    }
}

function Test-Download {
    param(
        [string]$Url,
        [int]$MaxSeconds
    )

    $format = "http=%{http_code};time=%{time_total};speed=%{speed_download};size=%{size_download}"
    $raw = & curl.exe -L -o NUL -sS --max-time $MaxSeconds -w $format $Url 2>$null

    $map = @{}
    foreach ($part in ($raw -split ";")) {
        $kv = $part -split "=", 2
        if ($kv.Count -eq 2) {
            $map[$kv[0]] = $kv[1]
        }
    }

    $speedBps = 0.0
    [double]::TryParse(($map["speed"] | ForEach-Object { $_ }), [ref]$speedBps) | Out-Null
    $timeSec = 0.0
    [double]::TryParse(($map["time"] | ForEach-Object { $_ }), [ref]$timeSec) | Out-Null
    $sizeBytes = 0.0
    [double]::TryParse(($map["size"] | ForEach-Object { $_ }), [ref]$sizeBytes) | Out-Null

    [PSCustomObject]@{
        HttpCode = $map["http"]
        DownloadSeconds = [Math]::Round($timeSec, 2)
        DownloadMB = [Math]::Round($sizeBytes / 1MB, 2)
        DownloadMiBps = [Math]::Round($speedBps / 1MB, 2)
        DownloadMbitps = [Math]::Round(($speedBps * 8) / 1MB, 2)
    }
}

$results = foreach ($region in $regions) {
    Write-Host ""
    Write-Host "Testing $($region.Region) - $($region.Host)" -ForegroundColor Cyan

    $pingStats = Test-PingStats -HostName $region.Host -Count $PingCount -TimeoutMs $PingTimeoutMs
    $tcpStats = Test-TcpConnect -HostName $region.Host -Port 443
    $downloadStats = Test-Download -Url $region.TestFile -MaxSeconds $DownloadMaxSeconds

    [PSCustomObject]@{
        Region = $region.Region
        Host = $region.Host
        LossPct = $pingStats.LossPct
        AvgPingMs = $pingStats.AvgPingMs
        MinPingMs = $pingStats.MinPingMs
        MaxPingMs = $pingStats.MaxPingMs
        Tcp443Ok = $tcpStats.Tcp443Ok
        Tcp443Ms = $tcpStats.Tcp443Ms
        HttpCode = $downloadStats.HttpCode
        DownloadSeconds = $downloadStats.DownloadSeconds
        DownloadMB = $downloadStats.DownloadMB
        DownloadMiBps = $downloadStats.DownloadMiBps
        DownloadMbitps = $downloadStats.DownloadMbitps
    }
}

Write-Host ""
Write-Host "Ranked by packet loss, then ping, then download speed:" -ForegroundColor Green
$ranked = $results | Sort-Object LossPct, AvgPingMs, @{ Expression = "DownloadMbitps"; Descending = $true }
$ranked | Format-Table -AutoSize

if ([string]::IsNullOrWhiteSpace($OutCsv)) {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $OutCsv = Join-Path (Get-Location).Path "_sandbox\proxy-expert-work\vultr-region-test-$timestamp.csv"
}

$outDir = Split-Path -Parent $OutCsv
if ($outDir) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}
$ranked | Export-Csv -LiteralPath $OutCsv -NoTypeInformation -Encoding UTF8
Write-Host ""
Write-Host "CSV saved to: $OutCsv" -ForegroundColor Green
