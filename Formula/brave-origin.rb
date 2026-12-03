require_relative "../lib/brave_origin"

class BraveOrigin < BraveOriginFormula
  desc "Brave browser with every feature enabled (upstream's \"Origin\" build)"
  homepage "https://brave.com/"
  license "MPL-2.0"

  # Upstream ships every stable release for both architectures.
  on_intel do
    url "https://github.com/brave/brave-browser/releases/download/v1.101.62/brave-origin-1.101.62-linux-amd64.zip"
    sha256 "c377d3ad3516b42ec573a5c413f55576acaeca92f863ba2b58b83dd8217c0704"
  end

  on_arm do
    url "https://github.com/brave/brave-browser/releases/download/v1.101.62/brave-origin-1.101.62-linux-arm64.zip"
    sha256 "7921f4eb03832fb9f0ce7b320e959e035e12ae472b529be5ad74971bc0a90de6"
  end

  channel "brave-origin"

  depends_on :linux

  test do
    assert_match version.to_s, shell_output("#{bin}/brave-origin --version")
  end
end
