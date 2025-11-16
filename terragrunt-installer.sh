#!/bin/bash

# Source: https://terragrunt.gruntwork.io/docs/getting-started/install/#convenience-scripts

set -euo pipefail

echo "installer: Installing terragrunt"

OS="linux"
ARCH="amd64"
VERSION="v0.93.8"
BINARY_NAME="terragrunt_${OS}_${ARCH}"

TARGET_DIR="/opt/terragrunt/$BINARY_NAME"
TARGET_PATH="$TARGET_DIR/bin"

mkdir -p $TARGET_PATH

curl -sL "https://github.com/gruntwork-io/terragrunt/releases/download/$VERSION/$BINARY_NAME" -o "$TARGET_PATH/terragrunt"

CHECKSUM="$(sha256sum "$TARGET_PATH/terragrunt" | awk '{print $1}')"

curl -sL "https://github.com/gruntwork-io/terragrunt/releases/download/$VERSION/SHA256SUMS" -o "$TARGET_DIR/SHA256SUMS"

EXPECTED_CHECKSUM="$(awk -v binary="$BINARY_NAME" '$2 == binary {print $1; exit}' $TARGET_DIR/SHA256SUMS)"

if [ "$CHECKSUM" == "$EXPECTED_CHECKSUM" ]; then
    echo "installer: Checksums match!"
else
    echo "installer: Checksums do not match!"
    exit 2
fi

chmod +x "$TARGET_PATH/terragrunt"

ln -s "$TARGET_PATH/terragrunt" /usr/bin/terragrunt
