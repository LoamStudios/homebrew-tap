# Written by scripts/update-workroom.sh from the release wkrm.ai offers.
class Workroom < Formula
  desc "Command-line client for Workroom"
  homepage "https://wkrm.ai"
  version "0.1.0"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://downloads.wkrm.ai/workroom-cli/0.1.0/workroom-cli-0.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "09b6891c5ffa0ef89c6fe0e4e36c0538fc41f6a135e5d95ae2373c7d1005e1bc"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://downloads.wkrm.ai/workroom-cli/0.1.0/workroom-cli-0.1.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "735d684519e5171035f9dc922fe39ba67135b2707f8fc07423b12639eb379383"
    end
  end

  def install
    bin.install "workroom"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/workroom --version")
  end
end
