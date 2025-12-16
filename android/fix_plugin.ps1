# Script untuk memperbaiki file build.gradle plugin yang rusak
$pluginPath = Join-Path $env:LOCALAPPDATA "Pub\Cache\hosted\pub.dev\qr_code_scanner-1.0.1\android\build.gradle"

Write-Host "Fixing corrupted build.gradle file..."

# Restore dari backup atau re-download plugin
Write-Host "Please run: flutter pub get"
Write-Host "Then run the patch script again"

# Atau kita bisa coba memperbaiki dengan menghapus semua baris namespace yang salah
if (Test-Path $pluginPath) {
    $content = Get-Content $pluginPath -Raw
    
    # Hapus semua baris yang berisi "namespace = "net.touchcapture.qr.flutterqr"X" dimana X adalah satu karakter
    $content = $content -replace '    namespace = "net\.touchcapture\.qr\.flutterqr"[a-zA-Z0-9\s]*\r?\n', ''
    
    # Tambahkan namespace yang benar setelah android {
    if ($content -match "(android\s*\{)") {
        $newContent = $content -replace "($1)", "`$1`n    namespace = `"net.touchcapture.qr.flutterqr`""
        Set-Content $pluginPath -Value $newContent -NoNewline
        Write-Host "File fixed!"
    }
}

