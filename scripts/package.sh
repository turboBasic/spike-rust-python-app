#!/usr/bin/env bash
# Build a target-native archive and, on Linux, a Debian package.
#
# Usage:
#   scripts/package.sh <triple>
#
# Example:
#   scripts/package.sh aarch64-apple-darwin

set -euo pipefail

main() {
  local triple="${1:?target triple required}"

  check_target "$triple"
  build_application
  build_plotter
  stage_application
  package_archive "$triple"
  if [[ "$triple" == "x86_64-unknown-linux-gnu" ]]; then
    package_deb
  fi
}

check_target() {
  local triple="$1"
  local host
  host="$(rustc -vV | sed -n 's/^host: //p')"
  [[ "$host" == "$triple" ]] || { echo "target $triple does not match host $host" >&2; exit 1; }
}

build_application() {
  cargo build --release --locked
}

build_plotter() {
  uv sync --locked
  uv run --locked pyinstaller --clean --noconfirm --onedir --name plot \
    --distpath build/pyi --workpath build/work --specpath build/spec plotter.py
}

stage_application() {
  rm -rf build/stage
  mkdir -p build/stage/bin build/stage/libexec/spike-rust-python-app/plot
  cp target/release/spike-rust-python-app build/stage/bin/
  cp -R build/pyi/plot/. build/stage/libexec/spike-rust-python-app/plot/
}

package_archive() {
  local triple="$1"
  local archive="spike-rust-python-app-$triple.tar.gz"
  mkdir -p dist
  tar -C build/stage -czf "dist/$archive" bin libexec
  if command -v sha256sum > /dev/null 2>&1; then
    (cd dist && sha256sum "$archive" > "$archive.sha256")
  else
    (cd dist && shasum -a 256 "$archive" > "$archive.sha256")
  fi
}

package_deb() {
  mkdir -p build/deb/DEBIAN build/deb/usr
  cp -R build/stage/. build/deb/usr/
  cat > build/deb/DEBIAN/control <<'EOF'
Package: spike-rust-python-app
Version: 0.1.0
Architecture: amd64
Maintainer: turboBasic <turboBasic@users.noreply.github.com>
Description: Rust CLI with a private Python plotter
EOF
  dpkg-deb --build --root-owner-group build/deb dist/spike-rust-python-app-amd64.deb
  if command -v sha256sum > /dev/null 2>&1; then
    (cd dist && sha256sum spike-rust-python-app-amd64.deb > spike-rust-python-app-amd64.deb.sha256)
  else
    (cd dist && shasum -a 256 spike-rust-python-app-amd64.deb > spike-rust-python-app-amd64.deb.sha256)
  fi
}

main "$@"
