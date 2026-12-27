#!/bin/bash
# Run from DesignKit with ~/.codex/background-build/run bash Examples/ThemeLab/run.sh UDID [launch arguments]
set -eu
cd "$(dirname "$0")/../.."
device=${1:?Supply a booted simulator UDID}
shift
out="${TMPDIR:-/tmp}/dk-theme-lab-$(basename "$PWD")"
app="$out/ThemeLab.app"
mkdir -p "$app"
sdk=$(xcrun --sdk iphonesimulator --show-sdk-path)
export SDKROOT="$sdk"
flags=(-sdk "$sdk" -target "$(uname -m)-apple-ios17.0-simulator" -parse-as-library -j 6)
if [[ Examples/ThemeLab/run.sh -nt "$out/libDesignKit.a" || ! -e "$out/libDesignKit.a" || -n "$(find Sources/DesignKit -name '*.swift' -newer "$out/libDesignKit.a" -print -quit)" ]]; then
    find Sources/DesignKit -name '*.swift' > "$out/sources"
    swiftc "${flags[@]}" -module-name DesignKit -emit-module -emit-module-path "$out/DesignKit.swiftmodule" \
        -emit-library -static @"$out/sources" -o "$out/libDesignKit.a"
fi
swiftc "${flags[@]}" -I "$out" -L "$out" -lDesignKit Examples/ThemeLab/*.swift -o "$app/ThemeLab"
cat > "$app/Info.plist" <<'PLIST'
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>ThemeLab</string>
<key>CFBundleIdentifier</key><string>local.designkit.ThemeLab</string>
<key>CFBundleName</key><string>Theme Lab</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>UILaunchScreen</key><dict/>
</dict></plist>
PLIST
codesign --force --sign - "$app"
xcrun simctl install "$device" "$app"
xcrun simctl launch --terminate-running-process "$device" local.designkit.ThemeLab "$@"
