#!/usr/bin/env bash
#
# Writes Formula/workroom.rb for the Workroom CLI release the site offers.
#
#   scripts/update-workroom.sh
#
# The site's install script (https://wkrm.ai/install.sh) carries the URL and
# the SHA-256 of each platform's file of the release offered on stable, so
# the formula is made from it and follows the same release. When the script
# names no file, or one this cannot read, the formula is left as it is.
#
# INSTALL_SCRIPT is where to read the install script, the site unless set.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="${INSTALL_SCRIPT:-https://wkrm.ai/install.sh}"

script="$(curl -fsSL "$SOURCE")"

# The value the install script gives <name>, or nothing.
value() { # <name>
  sed -n "s/^ *$1='\\([^']*\\)'\$/\\1/p" <<<"$script" | head -1
}

mac_url="$(value mac_url)"
mac_sha256="$(value mac_sha256)"
linux_url="$(value linux_url)"
linux_sha256="$(value linux_sha256)"

if [[ -z "$mac_url" || -z "$linux_url" ]]; then
  echo "update-workroom: the site offers no release for both platforms; nothing changed."
  exit 0
fi

url='^https://downloads\.wkrm\.ai/workroom-cli/([0-9]+\.[0-9]+\.[0-9]+)/workroom-cli-[0-9.]+-[a-z0-9_-]+\.tar\.gz$'
sha='^[0-9a-f]{64}$'
[[ "$mac_url" =~ $url ]] || { echo "update-workroom: not a release URL: $mac_url" >&2; exit 1; }
version="${BASH_REMATCH[1]}"
[[ "$linux_url" =~ $url && "${BASH_REMATCH[1]}" == "$version" ]] ||
  { echo "update-workroom: not a release URL of $version: $linux_url" >&2; exit 1; }
[[ "$mac_sha256" =~ $sha && "$linux_sha256" =~ $sha ]] ||
  { echo "update-workroom: a checksum is not a SHA-256." >&2; exit 1; }

mkdir -p "$ROOT/Formula"
cat >"$ROOT/Formula/workroom.rb" <<FORMULA
# Written by scripts/update-workroom.sh from the release wkrm.ai offers.
class Workroom < Formula
  desc "Command-line client for Workroom"
  homepage "https://wkrm.ai"
  version "$version"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "$mac_url"
      sha256 "$mac_sha256"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "$linux_url"
      sha256 "$linux_sha256"
    end
  end

  def install
    bin.install "workroom"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/workroom --version")
  end
end
FORMULA

echo "update-workroom: Formula/workroom.rb is at $version."
