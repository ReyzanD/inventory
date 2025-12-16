#!/bin/bash
# Script untuk patch qr_code_scanner plugin agar kompatibel dengan AGP 8.x
# Script ini akan menambahkan namespace ke build.gradle plugin

PLUGIN_PATH="$HOME/.pub-cache/hosted/pub.dev/qr_code_scanner-1.0.1/android/build.gradle"
MANIFEST_PATH="$HOME/.pub-cache/hosted/pub.dev/qr_code_scanner-1.0.1/android/src/main/AndroidManifest.xml"

if [ -f "$PLUGIN_PATH" ]; then
    if ! grep -q "namespace" "$PLUGIN_PATH"; then
        echo "Patching qr_code_scanner plugin..."
        
        # Baca namespace dari AndroidManifest.xml
        NAMESPACE="net.touchcapture.qr.flutterqr"
        if [ -f "$MANIFEST_PATH" ]; then
            PACKAGE=$(grep -oP 'package="\K[^"]+' "$MANIFEST_PATH" | head -1)
            if [ ! -z "$PACKAGE" ]; then
                NAMESPACE="$PACKAGE"
            fi
        fi
        
        # Tambahkan namespace setelah android {
        sed -i "s/android {/android {\n    namespace = \"$NAMESPACE\"/" "$PLUGIN_PATH"
        echo "Namespace added: $NAMESPACE"
    else
        echo "Namespace already exists in qr_code_scanner plugin"
    fi
else
    echo "qr_code_scanner plugin not found. Run 'flutter pub get' first"
fi

