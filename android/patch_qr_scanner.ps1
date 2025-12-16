# Script untuk patch qr_code_scanner plugin agar kompatibel dengan AGP 8.x
# Script ini akan menambahkan namespace ke build.gradle plugin

$pluginPath = Join-Path $env:LOCALAPPDATA "Pub\Cache\hosted\pub.dev\qr_code_scanner-1.0.1\android\build.gradle"
$manifestPath = Join-Path $env:LOCALAPPDATA "Pub\Cache\hosted\pub.dev\qr_code_scanner-1.0.1\android\src\main\AndroidManifest.xml"

if (Test-Path $pluginPath) {
    $lines = Get-Content $pluginPath
    $content = $lines -join "`n"
    
    # Cek apakah namespace sudah ada
    if ($content -notmatch "namespace\s*=") {
        Write-Host "Patching qr_code_scanner plugin..."
        
        # Baca namespace dari AndroidManifest.xml
        $namespace = "net.touchcapture.qr.flutterqr"
        if (Test-Path $manifestPath) {
            $manifestContent = Get-Content $manifestPath -Raw
            if ($manifestContent -match 'package="([^"]+)"') {
                $namespace = $matches[1]
            }
        }
        
        # Cari baris "android {" dan tambahkan namespace di baris berikutnya
        $newLines = @()
        $found = $false
        foreach ($line in $lines) {
            $newLines += $line
            if (-not $found -and $line -match "^\s*android\s*\{") {
                $newLines += "    namespace = `"$namespace`""
                $found = $true
            }
        }
        
        if ($found) {
            $newLines | Set-Content $pluginPath
            Write-Host "Namespace added: $namespace"
        } else {
            Write-Host "Could not find 'android {' block in build.gradle"
        }
    } else {
        Write-Host "Namespace already exists in qr_code_scanner plugin"
    }
} else {
    Write-Host "qr_code_scanner plugin not found at: $pluginPath"
    Write-Host "Run 'flutter pub get' first"
}

