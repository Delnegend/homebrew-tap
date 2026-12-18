require_relative "../lib/brave_origin"

class BraveOrigin < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" build)"
  homepage "https://brave.com/"
  license "MPL-2.0"

  # Upstream ships every stable release for both architectures.
  on_intel do
    url "https://github.com/brave/brave-browser/releases/download/v1.101.67/brave-origin-1.101.67-linux-amd64.zip"
    sha256 "5bd7a0253c29dd5961969ecac4d78b67f36f96d787b6f4c11404bda9cc64dab8"
  end

  on_arm do
    url "https://github.com/brave/brave-browser/releases/download/v1.101.67/brave-origin-1.101.67-linux-arm64.zip"
    sha256 "a8aa60f0de9c77f717411b6fc4f381070949f1c4c72f14d1ec5650e9826d8462"
  end

  channel "brave-origin"

  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin --version")
  end
end
