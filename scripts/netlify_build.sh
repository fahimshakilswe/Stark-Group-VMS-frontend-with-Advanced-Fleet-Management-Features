#!/usr/bin/env bash
# Netlify build script for Stark Group VMS Flutter Web frontend.
# - Installs the pinned Flutter SDK if it is not already present on the build image
# - Builds the web bundle with the Assignment 2 backend API base URL injected via --dart-define
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.9}"
API_BASE_URL="${API_BASE_URL:-https://stark-group-vms-backend-with-advanced.onrender.com/api/v1}"
FLUTTER_DIR="${HOME}/flutter-sdk"

echo "==> Building Stark Group VMS frontend"
echo "    Flutter:      ${FLUTTER_VERSION}"
echo "    API_BASE_URL: ${API_BASE_URL}"

if [ ! -x "${FLUTTER_DIR}/bin/flutter" ]; then
  echo "==> Flutter not found in build image; downloading ${FLUTTER_VERSION}"
  rm -rf "${FLUTTER_DIR}"
  git clone --depth 1 --branch "${FLUTTER_VERSION}" https://github.com/flutter/flutter.git "${FLUTTER_DIR}"
fi

export PATH="${FLUTTER_DIR}/bin:${PATH}"

flutter --version
flutter config --enable-web
flutter pub get
flutter build web --release --dart-define="API_BASE_URL=${API_BASE_URL}"

echo "==> Build complete: build/web"
