# Script untuk memeriksa dan patch qr_code_scanner plugin
$pluginPath = Join-Path $env:LOCALAPPDATA "Pub\Cache\hosted\pub.dev\qr_code_scanner-1.0.1\android\build.gradle"
$manifestPath = Join-Path $env:LOCALAPPDATA "Pub\Cache\hosted\pub.dev\qr_code_scanner-1.0.1\android\src\main\AndroidManifest.xml"

Write-Host "Checking plugin at: $pluginPath"

if (Test-Path $pluginPath) {
    $content = Get-Content $pluginPath -Raw
    
    Write-Host "Current content (first 30 lines):"
    Get-Content $pluginPath | Select-Object -First 30
    
    if ($content -match "namespace\s*=") {
        Write-Host "`nNamespace already exists!"
        $content | Select-String "namespace\s*="
    } else {
        Write-Host "`nNamespace NOT found. Patching..."
        
        # Baca namespace dari AndroidManifest.xml
        $namespace = "net.touchcapture.qr.flutterqr"
        if (Test-Path $manifestPath) {
            $manifestContent = Get-Content $manifestPath -Raw
            if ($manifestContent -match 'package="([^"]+)"') {
                $namespace = $matches[1]
                Write-Host "Found namespace in manifest: $namespace"
            }
        }
        
        # Tambahkan namespace setelah android {
        if ($content -match "(android\s*\{)") {
            $newContent = $content -replace "($1)", "`$1`n    namespace = `"$namespace`""
            Set-Content $pluginPath -Value $newContent -NoNewline
            Write-Host "`nPatch applied! Namespace added: $namespace"
            Write-Host "`nUpdated content (first 30 lines):"
            Get-Content $pluginPath | Select-Object -First 30
        } else {
            Write-Host "ERROR: Could not find 'android {' block in build.gradle"
        }
    }
} else {
    Write-Host "ERROR: Plugin not found at: $pluginPath"
    Write-Host "Please run 'flutter pub get' first"
}

