param([string]$Report, [switch]$DryRun)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$root = Split-Path $PSScriptRoot -Parent
$ic = [Globalization.CultureInfo]::InvariantCulture

# config.md: "key: value" lines
$cfg = @{}
foreach ($l in Get-Content "$root\config.md" -Encoding UTF8) {
    if ($l -match '^(\w+):\s*(.*?)\s*$') { $cfg[$Matches[1]] = $Matches[2] }
}
$today = (Get-Date).Date
$start = [datetime]::ParseExact($cfg.start, 'yyyy-MM-dd', $ic)
$days = [int]$cfg.days
$msgs = @(); $exitCode = 0

if (-not $Report) {
    # slug per contracts: kebab-case, ASCII only (đ -> dj)
    $s = ("$($cfg.group) $($cfg.subsegment)").ToLower().Trim()
    $s = $s.Replace('č','c').Replace('ć','c').Replace('š','s').Replace('ž','z').Replace('đ','dj')
    $slug = ($s -replace '[^a-z0-9]+', '-').Trim('-')
    $Report = "$root\reports\$($today.ToString('yyyy-MM-dd'))-$slug.json"
    # ponytail: series check only on the default path; an explicit -Report is a manual send
    if ($today -lt $start -or $today -gt $start.AddDays($days)) { exit 0 }
    if ($today -eq $start.AddDays($days)) {
        $msgs = @("Serija za $($cfg.group) je gotova. Izaberi sledeću grupu u config.md i pokreni /idea-start.")
    }
}

if (-not $msgs) {
    if (-not (Test-Path $Report)) {
        $msgs = @("Analiza za $($cfg.group) ($($today.ToString('yyyy-MM-dd'))) nije završena – noćni task nije napravio izveštaj.")
        $exitCode = 1
    } else {
        $r = Get-Content $Report -Raw -Encoding UTF8 | ConvertFrom-Json
        $sep = "`n━━━━━━━━━━━━━━━━━━━━━━━━`n​"   # divider + zero-width space so Discord keeps the gap
        $tg = $r.group; if ($r.subsegment) { $tg += " – $($r.subsegment)" }
        $msgs += "# 🧠 IdeaGenerator`n**$tg** · dan $($r.series_day)/$($r.series_days) · $($r.date)$sep"
        $n = @($r.ideas).Count; $k = 0
        foreach ($i in $r.ideas) {
            $k++
            $t = @{ p = "$($i.problem)"; e = "$($i.existing_solutions)"; o = "$($i.our_solution)" }
            $src = @($i.sources | ForEach-Object { "• [$(([uri]$_).Host -replace '^www\.', '')](<$_>)" })
            while ($true) {
                $m = "## 💡 Ideja $k/$n – $($i.title)`n`n" +
                     "🎯 **Ciljna grupa**`n$tg`n`n" +
                     "😣 **Problem**`n$($t.p)`n`n" +
                     "🏪 **Postojeća rešenja**`n$($t.e)`n`n" +
                     "✨ **Naše rešenje**`n$($t.o)`n`n" +
                     "🔗 **Izvori**`n$($src -join "`n")`n`n" +
                     "🛠️ **Težina implementacije:** $($i.difficulty)/10`n" +
                     "📈 **Verovatnoća uspeha:** $($i.success)/10`n> $($i.success_reason)$sep"
                $over = $m.Length - 2000
                if ($over -le 0) { break }
                if ($src.Count -gt 0) { $src = @($src | Select-Object -First ($src.Count - 1)); continue }
                $k = ($t.GetEnumerator() | Sort-Object { $_.Value.Length } -Descending | Select-Object -First 1).Key
                $v = $t[$k].TrimEnd('…'); $t[$k] = $v.Substring(0, [Math]::Max(0, $v.Length - $over - 1)) + '…'
            }
            $msgs += $m
        }
        $rej = @($r.rejected)
        if ($rej.Count -gt 0 -or @($r.ideas).Count -lt [int]$cfg.ideas) {
            $m = "## ❌ Pale`n" + (($rej | ForEach-Object { "• **$($_.title)** – $($_.reason)" }) -join "`n") +
                 "`n`n## 🧭 Preporuka`n$($r.recommendation)$sep"
            if ($m.Length -gt 2000) { $m = $m.Substring(0, 1999) + '…' }
            $msgs += $m
        }
    }
}

$hook = $null
if (-not $DryRun) {
    $envFile = "$root\.env"
    if (Test-Path $envFile) {
        foreach ($l in Get-Content $envFile -Encoding UTF8) {
            if ($l -match '^\s*DISCORD_WEBHOOK_URL\s*=\s*(\S+)\s*$') { $hook = $Matches[1].Trim('"', "'") }
        }
    }
    if (-not $hook) { Write-Error "DISCORD_WEBHOOK_URL nije pronadjen u .env (projekat root). Nista nije poslato."; exit 1 }
}

$n = 0
foreach ($m in $msgs) {
    if ($n++ -gt 0 -and -not $DryRun) { Start-Sleep -Seconds 1 }
    if ($DryRun) { "---- [$($m.Length) chars] ----"; $m; continue }
    $body = [Text.Encoding]::UTF8.GetBytes((@{ content = $m } | ConvertTo-Json -Compress))
    Invoke-RestMethod -Uri $hook -Method Post -ContentType 'application/json; charset=utf-8' -Body $body | Out-Null
}
exit $exitCode
