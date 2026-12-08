# Written by scripts/update-workroom.sh from the release wkrm.ai offers.
class Workroom < Formula
  desc "Command-line client for Workroom"
  homepage "https://wkrm.ai"
  version "0.2.1"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://downloads.wkrm.ai/workroom-cli/0.2.1/workroom-cli-0.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "3b190f21d3c44ccd48668b3dd1ae79cd9cb5877ae469df492eed8c90f6c98850"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://downloads.wkrm.ai/workroom-cli/0.2.1/workroom-cli-0.2.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "7c5f9e546bb24d0a7f2a326452b81a567a329e892d81aa4d7ead88aaab3ef733"
    end
  end

  def install
    bin.install "workroom"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/workroom --version")
  end
end
