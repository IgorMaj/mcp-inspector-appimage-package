#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
REPO_URL="https://github.com/modelcontextprotocol/inspector.git"
APP_DIR="$SCRIPT_DIR/Inspector.AppDir/usr/app"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

NODE_INDEX_URL="https://nodejs.org/download/release/index.json"

echo "Detecting latest Node.js LTS..."

NODE_VERSION="$(
    curl -fsSL "$NODE_INDEX_URL" |
    jq -r '[.[] | select(.lts != false and .lts != null)] | first | .version'
)"

if [[ -z "$NODE_VERSION" || "$NODE_VERSION" == "null" ]]; then
    echo "Failed to detect latest Node.js LTS version."
    exit 1
fi

NODE_ARCHIVE="node-${NODE_VERSION}-linux-x64.tar.xz"
NODE_URL="https://nodejs.org/dist/${NODE_VERSION}/${NODE_ARCHIVE}"

# Install Node.js and npm temporarily.
NODE_TMP="$TMP_DIR/node"
mkdir -p "$NODE_TMP"

echo "Downloading Node.js ${NODE_VERSION} in order to build the application..."
curl -fL "$NODE_URL" -o "$TMP_DIR/$NODE_ARCHIVE"

echo "Extracting Node.js..."
tar -xJf "$TMP_DIR/$NODE_ARCHIVE" \
    -C "$NODE_TMP" \
    --strip-components=1

export PATH="$NODE_TMP/bin:$PATH"

echo "Node.js: $(node --version)"
echo "npm: $(npm --version)"

echo "Cloning Inspector into temporary directory..."
git clone "$REPO_URL" "$TMP_DIR/inspector"

cd "$TMP_DIR/inspector"

echo "Installing dependencies..."
npm ci

echo "Building Web Client..."
cd "$TMP_DIR/inspector/clients/web"

npm run build

echo "Preparing $APP_DIR..."
mkdir -p "$APP_DIR"
rm -rf "$APP_DIR"/* "$APP_DIR"/.[!.]* "$APP_DIR"/..?*

echo "Copying build artifacts..."
cp -R "$TMP_DIR/inspector/clients/web/build" "$APP_DIR/"
cp -R "$TMP_DIR/inspector/clients/web/dist" "$APP_DIR/"

echo "Creating & Copying prod node_modules..."
cd "$TMP_DIR/inspector"
rm -rf node_modules
npm ci --omit=dev

cp -R node_modules "$APP_DIR/"

echo "Done."
