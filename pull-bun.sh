#!/usr/bin/env bash
set -euo pipefail

repo="oven-sh/bun"
install_dir=./Inspector.AppDir/usr/bin

mkdir -p "$install_dir"

# Detect architecture
case "$(uname -m)" in
    x86_64)
        asset="bun-linux-x64"
        ;;
    aarch64|arm64)
        asset="bun-linux-aarch64"
        ;;
    *)
        echo "Unsupported architecture: $(uname -m)" >&2
        exit 1
        ;;
esac

# Get the latest stable release tag
tag=$(curl -fsSL "https://api.github.com/repos/${repo}/releases/latest" |
    grep '"tag_name":' |
    head -1 |
    cut -d'"' -f4)


echo "Downloading Bun ${tag}..."

curl -fL --progress-bar \
    "https://github.com/${repo}/releases/download/${tag}/${asset}.zip" \
    -o /tmp/bun.zip

rm -rf /tmp/bun-extract
mkdir -p /tmp/bun-extract
unzip -q /tmp/bun.zip -d /tmp/bun-extract

mv "/tmp/bun-extract/${asset}/bun" "${install_dir}/bun"
chmod +x "${install_dir}/bun"

echo "Moved Bun binary to ${install_dir}/bun"

rm -rf /tmp/bun.zip /tmp/bun-extract
echo "Cleaned up temporary files"

