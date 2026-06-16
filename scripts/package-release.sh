#!/bin/bash
#
# Driftly のリリース用 zip を作成するスクリプト。
# Release 構成でビルドし、配布用の zip を dist/ に出力する。
#
# 使い方:
#   ./scripts/package-release.sh            # バージョン名は日付（例 20260616）
#   ./scripts/package-release.sh 1.0.0      # バージョン名を指定
#
set -euo pipefail

# リポジトリルートへ移動（このスクリプトの 1 つ上の階層）
cd "$(dirname "$0")/.."

VERSION="${1:-$(date +%Y%m%d)}"
PROJECT="Driftly/Driftly.xcodeproj"
SCHEME="Driftly"
DERIVED="build/DerivedData"
OUT_DIR="dist"
OUT_ZIP="${OUT_DIR}/Driftly-${VERSION}.zip"

echo "==> Release ビルド中 (version: ${VERSION})"
xcodebuild \
  -project "${PROJECT}" \
  -scheme "${SCHEME}" \
  -configuration Release \
  -derivedDataPath "${DERIVED}" \
  CODE_SIGN_IDENTITY="-" \
  build

APP_PATH="${DERIVED}/Build/Products/Release/Driftly.app"
if [ ! -d "${APP_PATH}" ]; then
  echo "エラー: ビルド成果物が見つかりません: ${APP_PATH}" >&2
  exit 1
fi

echo "==> zip を作成中: ${OUT_ZIP}"
mkdir -p "${OUT_DIR}"
rm -f "${OUT_ZIP}"
# ditto で macOS のメタデータを保ったまま圧縮（--keepParent で Driftly.app ごと格納）
ditto -c -k --sequesterRsrc --keepParent "${APP_PATH}" "${OUT_ZIP}"

echo ""
echo "✅ 完成: ${OUT_ZIP}"
echo "   GitHub の Releases にこの zip を添付してください。"
echo ""
echo "   ※ このアプリは ad-hoc 署名（未公証）です。ダウンロードしたユーザーは"
echo "      初回に Gatekeeper のブロックを解除する必要があります（README 参照）。"
