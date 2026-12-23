#!/usr/bin/env bash
set -euo pipefail

echo "============================================="
echo "🧪 Hydra AUR Packaging Validation"
echo "============================================="

for variant in hydra-downloader hydra-downloader-git; do
    dir="packaging/aur/${variant}"
    echo "🔍 Checking ${dir}..."

    test -f "${dir}/PKGBUILD" || { echo "❌ Missing ${dir}/PKGBUILD"; exit 1; }
    test -f "${dir}/.SRCINFO" || { echo "❌ Missing ${dir}/.SRCINFO"; exit 1; }
    test -f "${dir}/hydra-downloader.install" || { echo "❌ Missing ${dir}/hydra-downloader.install"; exit 1; }

    bash -n "${dir}/PKGBUILD"
    bash -n "${dir}/hydra-downloader.install"

    grep -q "^pkgbase = ${variant}$" "${dir}/.SRCINFO" || { echo "❌ .SRCINFO pkgbase mismatch in ${variant}"; exit 1; }
    grep -q "^pkgname = ${variant}$" "${dir}/.SRCINFO" || { echo "❌ .SRCINFO pkgname mismatch in ${variant}"; exit 1; }

    pkgver="$(bash -c "source '${dir}/PKGBUILD'; printf '%s' \"\$pkgver\"")"
    grep -q "^	pkgver = ${pkgver}$" "${dir}/.SRCINFO" || { echo "❌ .SRCINFO pkgver mismatch in ${variant}"; exit 1; }

    echo "  ✓ ${variant} PKGBUILD, .SRCINFO, and install script valid (pkgver=${pkgver})."
done

required_files=(
    "main.go"
    "cmd/hydra-cli/main.go"
    "cmd/hydra-tui/main.go"
    "packaging/tray/hydra-tray"
    "packaging/gui/hydra-gui"
    "packaging/extension/hydra-native-host"
    "packaging/systemd/hydra.service"
    "packaging/desktop/hydra.desktop"
    "packaging/desktop/hydra-gui.desktop"
    "packaging/autostart/hydra-daemon.desktop"
    "packaging/autostart/hydra-tray.desktop"
    "packaging/icons/hydra.svg"
    "packaging/extension/org.hydra.downloader.json"
    "LICENSE"
)

for f in "${required_files[@]}"; do
    test -f "$f" || { echo "❌ Missing packaged source file: $f"; exit 1; }
done

echo "  ✓ All packaged source files verified."
echo "============================================="
echo "🎉 AUR validation SUCCESSFUL!"
echo "============================================="
