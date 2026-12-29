# Doc tinh trang may Windows, in ra JSON. Chi doc, khong thay doi gi.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$loi = @()

function Doc($ten, [scriptblock]$lenh) {
    try { & $lenh } catch { $script:loi += "${ten}: $($_.Exception.Message)"; $null }
}

$os = Doc 'HeDieuHanh' { Get-CimInstance Win32_OperatingSystem }
$dia = Doc 'ODia' {
    Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Where-Object { $_.Size -gt 0 } | ForEach-Object {
        [pscustomobject]@{ O = $_.DeviceID; TongGB = [math]::Round($_.Size / 1GB, 1); ConGB = [math]::Round($_.FreeSpace / 1GB, 1); ConPhanTram = [math]::Round(100 * $_.FreeSpace / $_.Size, 1) }
    }
}
$pin = Doc 'Pin' { Get-CimInstance Win32_Battery | Select-Object -First 1 -ExpandProperty EstimatedChargeRemaining }
$defender = Doc 'Defender' {
    $d = Get-MpComputerStatus
    [pscustomobject]@{ BaoVeThoiGianThuc = $d.RealTimeProtectionEnabled; TuoiMauVirusNgay = $d.AntivirusSignatureAge }
}
$tuongLua = Doc 'TuongLua' { Get-NetFirewallProfile | ForEach-Object { [pscustomobject]@{ Ten = "$($_.Name)"; Bat = "$($_.Enabled)" } } }
$loiHeThong = Doc 'NhatKy' {
    try {
        Get-WinEvent -FilterHashtable @{ LogName = 'System'; Level = 1, 2; StartTime = (Get-Date).AddDays(-1) } -MaxEvents 200 |
            Group-Object ProviderName | Sort-Object Count -Descending | Select-Object -First 5 Name, Count
    } catch {
        if ($_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*') { throw }
    }
}
$tienTrinh = Doc 'TienTrinh' { Get-Process }
$tonRam = $tienTrinh | Group-Object ProcessName | ForEach-Object {
    [pscustomobject]@{ Ten = $_.Name; RamMB = [math]::Round(($_.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB) }
} | Sort-Object RamMB -Descending | Select-Object -First 8

$theoDoi = [ordered]@{}
foreach ($ten in 'Zalo', 'chrome', 'msedge', 'Claude') {
    $theoDoi[$ten] = if ($null -eq $tienTrinh) { $null } else { [bool]($tienTrinh | Where-Object ProcessName -eq $ten) }
}

[ordered]@{
    ThoiGian         = (Get-Date).ToString('yyyy-MM-dd HH:mm')
    Windows          = if ($os) { "$($os.Caption) $($os.Version)" } else { $null }
    SoNgayChuaTatMay = if ($os) { [math]::Round(((Get-Date) - $os.LastBootUpTime).TotalDays, 1) } else { $null }
    RamDungPhanTram  = if ($os) { [math]::Round(100 * (1 - $os.FreePhysicalMemory / $os.TotalVisibleMemorySize), 1) } else { $null }
    PinPhanTram      = $pin
    ODia             = @($dia)
    Defender         = $defender
    TuongLua         = @($tuongLua)
    LoiHeThong24h    = @($loiHeThong)
    TonRamNhat       = @($tonRam)
    DangChay         = $theoDoi
    Loi              = $loi
} | ConvertTo-Json -Depth 4
