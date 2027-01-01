#!/usr/bin/env bash
set -euo pipefail

APP_PATH="${1:-build/Build/Products/Release-iphoneos/Posticker.app}"
OUTPUT="${2:-Posticker-unsigned.ipa}"

if [[ ! -d "$APP_PATH" ]]; then
  echo "找不到应用包: $APP_PATH" >&2
  exit 1
fi

WORKDIR="$(mktemp -d)"
mkdir -p "$WORKDIR/Payload"
cp -R "$APP_PATH" "$WORKDIR/Payload/"
(
  cd "$WORKDIR"
  zip -qry "$OLDPWD/$OUTPUT" Payload
)
rm -rf "$WORKDIR"
echo "已生成未签名 IPA: $OUTPUT"
