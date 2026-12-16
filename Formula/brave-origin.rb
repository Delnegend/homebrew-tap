require_relative "../lib/brave_origin"

class BraveOrigin < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" build)"
  homepage "https://brave.com/"
  license "MPL-2.0"

  # Upstream ships every stable release for both architectures.
  on_intel do
    url "https://github.com/brave/brave-browser/releases/download/v1.101.66/brave-origin-1.101.66-linux-amd64.zip"
    sha256 "14b8d88b48a7e2b393459b7aae8d8d39d665e0a6480c31b3d3cfac03a03455a8"
  end

  on_arm do
    url "https://github.com/brave/brave-browser/releases/download/v1.101.66/brave-origin-1.101.66-linux-arm64.zip"
    sha256 "4787d8d073f888da8c7693d93bf174988492c94158ed6467d2b0f05490b63866"
  end

  channel "brave-origin"

  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin --version")
  end
end
