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

stage_application() {
  rm -rf build/stage
  mkdir -p build/stage/bin build/stage/lib/spike-rust-python-app
  cp target/release/spike-rust-python-app build/stage/bin/
  cp plotter.py build/stage/lib/spike-rust-python-app/
  test "$(find build/stage -type f | wc -l | tr -d ' ')" -eq 2
}

package_archive() {
  local triple="$1"
  local archive="spike-rust-python-app-$triple.tar.gz"
  mkdir -p dist
  tar -C build/stage -czf "dist/$archive" bin lib
  if command -v sha256sum > /dev/null 2>&1; then
    (cd dist && sha256sum "$archive" > "$archive.sha256")
  else
    (cd dist && shasum -a 256 "$archive" > "$archive.sha256")
  fi
}

package_deb() {
  rm -rf build/deb
  mkdir -p build/deb/DEBIAN build/deb/usr
  cp -R build/stage/. build/deb/usr/
  cat > build/deb/DEBIAN/control <<'EOF'
Package: spike-rust-python-app
Version: 0.1.1
Architecture: amd64
Maintainer: turboBasic <turboBasic@users.noreply.github.com>
Depends: python3 (>= 3.14~), python3-matplotlib
Description: Rust CLI with an OS-managed Python plotter
EOF
  dpkg-deb --build --root-owner-group build/deb dist/spike-rust-python-app-amd64.deb
  if command -v sha256sum > /dev/null 2>&1; then
    (cd dist && sha256sum spike-rust-python-app-amd64.deb > spike-rust-python-app-amd64.deb.sha256)
  else
    (cd dist && shasum -a 256 spike-rust-python-app-amd64.deb > spike-rust-python-app-amd64.deb.sha256)
  fi
}

main "$@"
