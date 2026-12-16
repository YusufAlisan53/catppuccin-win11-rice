<#
.SYNOPSIS
    Multi-Calendar Google Calendar (.ics) Sync with RRULE Support (0 MB resident RAM)
.DESCRIPTION
    Reads one or more private Google Calendar .ics URLs from secrets\gcal_url.txt,
    expands single & recurring events (DAILY/WEEKLY/MONTHLY + EXDATE) for the next 14 days,
    converts to local time, and writes UTF-16 LE output to secrets\gcal_cache.txt for Rainmeter.
#>

$ErrorActionPreference = "SilentlyContinue"
$root      = Split-Path -Parent $PSScriptRoot
$urlFile   = Join-Path $root "secrets\gcal_url.txt"
$cacheFile = Join-Path $root "secrets\gcal_cache.txt"

function Write-RainmeterText([string[]]$Lines) {
    $joined = ($Lines -join "`r`n")
    [System.IO.File]::WriteAllText($cacheFile, $joined, [System.Text.Encoding]::Unicode)
}

function Parse-IcsDateTime([string]$raw, [ref]$isAllDay) {
    $isAllDay.Value = $false
    $v = $raw.Trim()
    try {
        if ($v -match "^(\d{8})T(\d{6})Z$") {
            return [DateTime]::ParseExact($v, "yyyyMMdd'T'HHmmss'Z'", [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::AssumeUniversal).ToLocalTime()
        } elseif ($v -match "^(\d{8})T(\d{6})$") {
            return [DateTime]::ParseExact($v, "yyyyMMdd'T'HHmmss", [Globalization.CultureInfo]::InvariantCulture)
        } elseif ($v -match "^(\d{8})$") {
            $isAllDay.Value = $true
            return [DateTime]::ParseExact($v, "yyyyMMdd", [Globalization.CultureInfo]::InvariantCulture)
        }
    } catch {}
    return $null
}

$icsUrls = @()
if (Test-Path $urlFile) {
    $icsUrls = @(Get-Content $urlFile -Encoding UTF8 |
        ForEach-Object { $_.Trim() } |
        Where-Object { $_ -and -not $_.StartsWith("#") -and $_.StartsWith("http") })
}

if ($icsUrls.Count -eq 0) {
    Write-RainmeterText @(
        "Google Calendar not connected yet."
        "Click here -> paste your private .ics"
        "URL in secrets\gcal_url.txt & save."
    )
    exit 0
}

$now        = Get-Date
$todayStart = $now.Date
$horizon    = $todayStart.AddDays(14).AddSeconds(-1)
$dayMap     = @{ "MO"=1; "TU"=2; "WE"=3; "TH"=4; "FR"=5; "SA"=6; "SU"=0 }

$events     = New-Object System.Collections.Generic.List[object]
$fetchedAny = $false

foreach ($url in $icsUrls) {
    $tmpIcs = Join-Path $env:TEMP ("gcal_tmp_" + [guid]::NewGuid().ToString("N") + ".ics")
    & curl.exe -sSL --max-time 12 $url -o $tmpIcs
    if (-not (Test-Path $tmpIcs) -or (Get-Item $tmpIcs).Length -lt 20) {
        Remove-Item $tmpIcs -Force -ErrorAction SilentlyContinue
        continue
    }
    $fetchedAny = $true
    $rawText = [System.IO.File]::ReadAllText($tmpIcs, [System.Text.Encoding]::UTF8)
    Remove-Item $tmpIcs -Force -ErrorAction SilentlyContinue

    $text  = $rawText -replace "`r`n[ \t]", "" -replace "`n[ \t]", ""
    $lines = $text -split "`r?`n"

    $inEvent    = $false
    $summary    = ""
    $dtStartRaw = ""
    $rruleRaw   = ""
    $exDates    = New-Object System.Collections.Generic.HashSet[string]

    foreach ($line in $lines) {
        $l = $line.Trim()
        if ($l -eq "BEGIN:VEVENT") {
            $inEvent = $true; $summary = ""; $dtStartRaw = ""; $rruleRaw = ""
            $exDates = New-Object System.Collections.Generic.HashSet[string]
        } elseif ($l -eq "END:VEVENT" -and $inEvent) {
            $inEvent = $false
            if ($summary -and $dtStartRaw) {
                $allDay = $false
                $dt = Parse-IcsDateTime $dtStartRaw ([ref]$allDay)
                if (-not $dt) { continue }

                $cleanTitle = $summary -replace "\\,", "," -replace "\\;", ";" -replace "\\n", " " -replace "\\\\", "\"
                if ($cleanTitle.Length -gt 24) { $cleanTitle = $cleanTitle.Substring(0, 23) + "…" }

                if (-not $rruleRaw) {
                    $minLimit = if ($allDay) { $todayStart } else { $now.AddMinutes(-30) }
                    if ($dt -ge $minLimit -and $dt -le $horizon) {
                        $events.Add([PSCustomObject]@{ Start = $dt; AllDay = $allDay; Title = $cleanTitle })
                    }
                } else {
                    $parts = @{}
                    foreach ($kv in ($rruleRaw -split ";")) {
                        if ($kv -match "^([^=]+)=(.*)$") { $parts[$Matches[1]] = $Matches[2] }
                    }
                    $freq = $parts["FREQ"]
                    $interval = 1
                    if ($parts.ContainsKey("INTERVAL")) { [int]::TryParse($parts["INTERVAL"], [ref]$interval) | Out-Null }
                    if ($interval -lt 1) { $interval = 1 }

                    $until = $horizon
                    if ($parts.ContainsKey("UNTIL")) {
                        $uAllDay = $false
                        $uDt = Parse-IcsDateTime $parts["UNTIL"] ([ref]$uAllDay)
                        if ($uDt -and $uDt -lt $until) { $until = $uDt }
                    }

                    $maxEnd = if ($until -lt $horizon) { $until } else { $horizon }
                    if ($dt -gt $maxEnd) { continue }
                    $minLimit = if ($allDay) { $todayStart } else { $now.AddMinutes(-30) }

                    if ($freq -eq "WEEKLY") {
                        $targetDays = @()
                        if ($parts.ContainsKey("BYDAY")) {
                            foreach ($dCode in ($parts["BYDAY"] -split ",")) {
                                $code2 = $dCode.Trim()
                                if ($code2.Length -gt 2) { $code2 = $code2.Substring($code2.Length - 2) }
                                if ($dayMap.ContainsKey($code2)) { $targetDays += $dayMap[$code2] }
                            }
                        }
                        if ($targetDays.Count -eq 0) { $targetDays = @([int]$dt.DayOfWeek) }
                        for ($d = $todayStart; $d -le $maxEnd.Date; $d = $d.AddDays(1)) {
                            if ($d -lt $dt.Date) { continue }
                            if ($targetDays -contains [int]$d.DayOfWeek) {
                                $weeksDiff = [math]::Floor((($d - $dt.Date).TotalDays) / 7)
                                if ($interval -gt 1 -and ($weeksDiff % $interval) -ne 0) { continue }
                                $cand = $d.Date.Add($dt.TimeOfDay)
                                if ($cand -ge $minLimit -and $cand -le $maxEnd -and -not $exDates.Contains($cand.ToString("yyyyMMdd"))) {
                                    $events.Add([PSCustomObject]@{ Start = $cand; AllDay = $allDay; Title = $cleanTitle })
                                }
                            }
                        }
                    } elseif ($freq -eq "DAILY") {
                        for ($d = $todayStart; $d -le $maxEnd.Date; $d = $d.AddDays(1)) {
                            if ($d -lt $dt.Date) { continue }
                            $daysDiff = [int]($d - $dt.Date).TotalDays
                            if (($daysDiff % $interval) -ne 0) { continue }
                            $cand = $d.Date.Add($dt.TimeOfDay)
                            if ($cand -ge $minLimit -and $cand -le $maxEnd -and -not $exDates.Contains($cand.ToString("yyyyMMdd"))) {
                                $events.Add([PSCustomObject]@{ Start = $cand; AllDay = $allDay; Title = $cleanTitle })
                            }
                        }
                    } elseif ($freq -eq "MONTHLY") {
                        $cand = $dt; $guard = 0
                        while ($cand -le $maxEnd -and $guard -lt 240) {
                            $guard++
                            if ($cand -ge $minLimit -and -not $exDates.Contains($cand.ToString("yyyyMMdd"))) {
                                $events.Add([PSCustomObject]@{ Start = $cand; AllDay = $allDay; Title = $cleanTitle })
                            }
                            $cand = $cand.AddMonths($interval)
                        }
                    }
                }
            }
        } elseif ($inEvent) {
            if ($l -match "^SUMMARY[^:]*:(.*)$")     { $summary = $Matches[1] }
            elseif ($l -match "^DTSTART[^:]*:(.*)$") { $dtStartRaw = $Matches[1] }
            elseif ($l -match "^RRULE:(.*)$")        { $rruleRaw = $Matches[1] }
            elseif ($l -match "^EXDATE[^:]*:(.*)$")  {
                foreach ($exItem in ($Matches[1] -split ",")) {
                    if ($exItem.Trim() -match "^(\d{8})") { [void]$exDates.Add($Matches[1]) }
                }
            }
        }
    }
}

if (-not $fetchedAny) {
    Write-RainmeterText @("Could not sync calendar.", "Check internet connection.")
    exit 0
}

$seen = New-Object System.Collections.Generic.HashSet[string]
$upcoming = $events | Sort-Object Start | Where-Object {
    $k = "$($_.Start.ToString('yyyyMMddHHmm'))|$($_.Title)"
    $seen.Add($k)
} | Select-Object -First 7

if (-not $upcoming -or $upcoming.Count -eq 0) {
    Write-RainmeterText @("No upcoming events in the next 14 days.")
    exit 0
}

$outLines = foreach ($ev in $upcoming) {
    $dayLabel = if ($ev.Start.Date -eq $todayStart) { "Today" }
                elseif ($ev.Start.Date -eq $todayStart.AddDays(1)) { "Tomorrow" }
                else { $ev.Start.ToString("dd MMM") }
    $timeLabel = if ($ev.AllDay) { "All day" } else { $ev.Start.ToString("HH:mm") }
    "• $dayLabel $timeLabel · $($ev.Title)"
}

Write-RainmeterText $outLines
