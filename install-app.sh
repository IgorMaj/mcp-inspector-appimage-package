#!/usr/bin/env bash
set -euo pipefail

# Configuration
SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
REPO_URL="https://github.com/modelcontextprotocol/inspector.git"
APP_DIR="$SCRIPT_DIR/Inspector.AppDir/usr/app"
BUN_PATH="$SCRIPT_DIR/Inspector.AppDir/usr/bin/bun"

# Create a temporary directory and ensure it is removed on exit.
TMP_DIR="$(mktemp -d)"
TMP_BIN="$TMP_DIR/bin"
trap 'rm -rf "$TMP_DIR"' EXIT

# Register npm, node and bum shims and temporarily add them to PATH
echo "Registering npm and node shims via bun..."
mkdir -p "$TMP_BIN"
cat > "$TMP_BIN/npm" <<EOF
#!/bin/sh
exec "$BUN_PATH" "\$@"
EOF

cat > "$TMP_BIN/node" <<EOF
#!/bin/sh
exec "$BUN_PATH" "\$@"
EOF

cat > "$TMP_BIN/bun" <<EOF
#!/bin/sh
exec "$BUN_PATH" "\$@"
EOF

chmod +x "$TMP_BIN/npm" "$TMP_BIN/node" "$TMP_BIN/bun"
export PATH="$TMP_BIN:$PATH"

echo "Cloning Inspector into temporary directory..."
git clone "$REPO_URL" "$TMP_DIR/inspector"

cd "$TMP_DIR/inspector"

echo "Installing dependencies..."
$BUN_PATH install

echo "Building Web Client..."
cd "$TMP_DIR/inspector/clients/web"
$BUN_PATH run build

echo "Preparing $APP_DIR..."
mkdir -p "$APP_DIR"
rm -rf "$APP_DIR"/* "$APP_DIR"/.[!.]* "$APP_DIR"/..?*

echo "Copying build artifacts..."
cp -R "$TMP_DIR/inspector/clients/web/build" "$APP_DIR/"
cp -R "$TMP_DIR/inspector/clients/web/dist" "$APP_DIR/"

echo "Creating & Copying prod node_modules..."
cd "$TMP_DIR/inspector"
rm -rf node_modules
$BUN_PATH install --production --frozen-lockfile
cp -R node_modules "$APP_DIR/"

echo "Cleaning up temporary directory..."
rm -rf "$TMP_DIR"

echo "Done."
