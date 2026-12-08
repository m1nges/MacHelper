#!/usr/bin/env bash
set -euo pipefail

REPO="m1nges/MacHelper"
APP_NAME="MacHelper.app"
DEST="/Applications/$APP_NAME"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "⬇️  Скачиваю последнюю версию MacHelper..."
DOWNLOAD_URL="https://github.com/$REPO/releases/latest/download/MacHelper.app.zip"
curl -fL "$DOWNLOAD_URL" -o "$TMP_DIR/MacHelper.app.zip"

echo "📦 Распаковываю..."
ditto -x -k "$TMP_DIR/MacHelper.app.zip" "$TMP_DIR"

if pgrep -x MacHelper >/dev/null 2>&1; then
    echo "🔄 Останавливаю предыдущий MacHelper..."
    pkill -x MacHelper || true
    sleep 0.5
fi

echo "🚀 Устанавливаю в $DEST..."
rm -rf "$DEST"
mv "$TMP_DIR/$APP_NAME" "$DEST"
xattr -cr "$DEST"

# Если у пользователя создан локальный сертификат MacHelper Local / MacHelper Dev — подписываем им,
# чтобы разрешения macOS (Микрофон / Универсальный доступ) сохранялись при будущих обновлениях
SIGN_ID="$(security find-identity -v -p codesigning 2>/dev/null | grep -m1 -E 'MacHelper Local|MacHelper Dev' | awk '{print $2}' || true)"
if [ -n "$SIGN_ID" ]; then
    echo "🔏 Переподписываю локальным сертификатом ($SIGN_ID)..."
    codesign --force --deep --sign "$SIGN_ID" "$DEST"
fi

echo "✅ Готово! Запускаю MacHelper..."
open "$DEST"
