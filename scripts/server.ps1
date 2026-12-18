# Script untuk membagikan APK Inventra ke HP lewat Wi-Fi lokal
$port = 8080
$apkPath = Join-Path $PSScriptRoot "..\app\build\outputs\apk\debug\app-debug.apk"
$apkPath = [System.IO.Path]::GetFullPath($apkPath)

if (!(Test-Path $apkPath)) {
    # Cek fallback di root
    $rootApk = Join-Path $PSScriptRoot "..\Inventra.apk"
    if (Test-Path $rootApk) {
        $apkPath = [System.IO.Path]::GetFullPath($rootApk)
    } else {
        Write-Host "[!] File APK belum ditemukan di: $apkPath" -ForegroundColor Red
        Write-Host "[*] Silakan build APK terlebih dahulu (.\gradlew.bat assembleDebug)" -ForegroundColor Yellow
        Exit 1
    }
}

# Cari IP Wi-Fi
$ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { 
    $_.InterfaceAlias -like '*Wi-Fi*' -or $_.InterfaceAlias -like '*WLAN*' -or $_.IPAddress -like '192.168.*' -or $_.IPAddress -like '10.*'
} | Select-Object -First 1).IPAddress

if (!$ip) {
    $ip = "localhost"
}

$listener = New-Object System.Net.HttpListener
$prefix = "http://*:$port/"
try {
    $listener.Prefixes.Add($prefix)
    $listener.Start()
} catch {
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://localhost:$port/")
    $listener.Prefixes.Add("http://${ip}:$port/")
    $listener.Start()
}

$apkItem = Get-Item $apkPath
$apkSizeMB = [math]::Round($apkItem.Length / 1MB, 2)
$apkTime = $apkItem.LastWriteTime.ToString("HH:mm:ss dd/MM/yyyy")

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " INVENTRA POLINELA - APK SHARING SERVER LOKAL" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "Status        : Berjalan & Siap Digunakan..." -ForegroundColor Green
Write-Host "Ukuran APK    : $apkSizeMB MB" -ForegroundColor White
Write-Host "Build Terbaru : $apkTime (SUDAH TER-UPDATE)" -ForegroundColor Yellow
Write-Host ""
Write-Host ">> CARA BUKA DI HP KAMU ATAU DOSEN <<" -ForegroundColor Yellow
Write-Host "1. Pastikan HP dan Laptop terhubung ke Wi-Fi / Hotspot yang SAMA." -ForegroundColor White
Write-Host "2. Buka Browser (Google Chrome) di HP kamu." -ForegroundColor White
Write-Host "3. Ketik link ini di HP:" -ForegroundColor White
Write-Host "   👉 http://${ip}:${port}/" -ForegroundColor Cyan
Write-Host ""
Write-Host "Tekan CTRL+C di jendela ini untuk mematikan server jika sudah selesai." -ForegroundColor DarkGray
Write-Host "==========================================================" -ForegroundColor Cyan

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        $freshItem = Get-Item $apkPath
        $freshSizeMB = [math]::Round($freshItem.Length / 1MB, 2)
        $freshTime = $freshItem.LastWriteTime.ToString("HH:mm:ss")

        if ($request.Url.AbsolutePath -eq "/download") {
            $bytes = [System.IO.File]::ReadAllBytes($apkPath)
            $response.ContentType = "application/vnd.android.package-archive"
            $response.AddHeader("Content-Disposition", "attachment; filename=Inventra.apk")
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
            $response.OutputStream.Close()
            Write-Host "[+] APK terbaru berhasil di-download oleh: $($request.RemoteEndPoint.Address)" -ForegroundColor Green
        } else {
            $html = @"
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Download INVENTRA POLINELA</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; }
        body { background-color: #F8F9FA; color: #111; display: flex; justify-content: center; align-items: center; min-height: 100vh; padding: 20px; }
        .card { background: #FFFFFF; border: 3px solid #0D1B2A; box-shadow: 6px 6px 0px #0D1B2A; border-radius: 16px; max-width: 440px; width: 100%; padding: 28px 24px; text-align: center; }
        .badge { display: inline-block; background: #E0A96D; color: #0D1B2A; font-weight: 800; font-size: 11px; padding: 6px 12px; border: 2px solid #0D1B2A; border-radius: 999px; margin-bottom: 16px; text-transform: uppercase; letter-spacing: 0.5px; }
        h1 { font-size: 26px; font-weight: 900; margin-bottom: 8px; color: #0D1B2A; }
        p.sub { font-size: 13.5px; color: #555; margin-bottom: 20px; line-height: 1.5; }
        .update-tag { background: #E6FBF2; border: 2px solid #00B074; border-radius: 8px; padding: 8px; font-size: 12px; font-weight: 700; color: #0D7A53; margin-bottom: 18px; }
        .btn-download { display: block; width: 100%; background: #0D1B2A; color: #FFFFFF; text-decoration: none; font-weight: 900; font-size: 16px; padding: 16px 20px; border: 3px solid #0D1B2A; border-radius: 12px; box-shadow: 4px 4px 0px #E0A96D; transition: all 0.1s ease; margin-bottom: 20px; }
        .btn-download:active { transform: translate(3px, 3px); box-shadow: 1px 1px 0px #0D1B2A; }
        .info-box { background: #F1F4F9; border: 2px solid #0D1B2A; border-radius: 10px; padding: 14px; text-align: left; font-size: 13px; line-height: 1.6; }
        .info-box strong { color: #0D1B2A; display: block; margin-bottom: 4px; }
        .footer { font-size: 12px; color: #888; margin-top: 20px; }
    </style>
</head>
<body>
    <div class="card">
        <div class="badge">D3 Manajemen Informatika • MI 5B Polinela</div>
        <h1>INVENTRA</h1>
        <p class="sub">Sistem Manajemen Inventaris & Peminjaman Alat Terpadu Politeknik Negeri Lampung.</p>
        <div class="update-tag">✓ APK Siap Download ($freshSizeMB MB)</div>
        <a href="/download" class="btn-download">⬇ DOWNLOAD APK INVENTRA</a>
        <div class="info-box">
            <strong>Petunjuk Pemasangan di HP Android:</strong>
            1. Klik tombol Download di atas.<br>
            2. Jika muncul peringatan keamanan browser, pilih <em>"Tetap Download"</em>.<br>
            3. Buka file hasil unduhan dan pilih <em>"Install"</em>.<br>
            4. Aplikasi langsung siap dibuka & dijalankan!
        </div>
        <div class="footer">Politeknik Negeri Lampung • Pemrograman Berbasis Mobile</div>
    </div>
</body>
</html>
"@
            $buffer = [System.Text.Encoding]::UTF8.GetBytes($html)
            $response.ContentType = "text/html; charset=utf-8"
            $response.ContentLength64 = $buffer.Length
            $response.OutputStream.Write($buffer, 0, $buffer.Length)
            $response.OutputStream.Close()
        }
    } catch {
        # Abaikan error per request
    }
}

